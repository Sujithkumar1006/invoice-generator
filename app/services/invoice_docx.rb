require "cgi"
require "stringio"
require "zlib"

class InvoiceDocx
  include InvoiceDocxConstants

  def initialize(invoice)
    @invoice = invoice
    @business = invoice.business
    @bank_detail = @business.bank_detail
  end

  def render
    SimpleZipArchive.build(
      "[Content_Types].xml" => CONTENT_TYPE_OVERRIDES,
      "_rels/.rels" => PACKAGE_RELS,
      "word/document.xml" => document_xml,
      "word/styles.xml" => STYLES,
      "word/_rels/document.xml.rels" => DOCUMENT_RELS
    )
  end

  private

  attr_reader :invoice, :business, :bank_detail

  def document_xml
    <<~XML
      <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
      <w:document xmlns:wpc="http://schemas.microsoft.com/office/word/2010/wordprocessingCanvas"
        xmlns:mc="http://schemas.openxmlformats.org/markup-compatibility/2006"
        xmlns:o="urn:schemas-microsoft-com:office:office"
        xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"
        xmlns:m="http://schemas.openxmlformats.org/officeDocument/2006/math"
        xmlns:v="urn:schemas-microsoft-com:vml"
        xmlns:wp14="http://schemas.microsoft.com/office/word/2010/wordprocessingDrawing"
        xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing"
        xmlns:w10="urn:schemas-microsoft-com:office:word"
        xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"
        xmlns:w14="http://schemas.microsoft.com/office/word/2010/wordml"
        xmlns:wpg="http://schemas.microsoft.com/office/word/2010/wordprocessingGroup"
        xmlns:wpi="http://schemas.microsoft.com/office/word/2010/wordprocessingInk"
        xmlns:wne="http://schemas.microsoft.com/office/word/2006/wordml"
        xmlns:wps="http://schemas.microsoft.com/office/word/2010/wordprocessingShape"
        mc:Ignorable="w14 wp14">
        <w:body>
          #{paragraph_xml(business.name.to_s.upcase, bold: true, align: "center", size: 24, spacing_after: 40)}
          #{header_table_xml}
          #{spacer(height: 20)}
          #{parties_table_xml}
          #{spacer(height: 20)}
          #{shipment_table_xml}
          #{spacer(height: 20)}
          #{goods_table_xml}
          #{spacer(height: 40)}
          #{supporting_table_xml}
          <w:sectPr>
            <w:pgSz w:w="11906" w:h="16838"/>
            <w:pgMar w:top="900" w:right="720" w:bottom="900" w:left="720" w:header="500" w:footer="500" w:gutter="0"/>
          </w:sectPr>
        </w:body>
      </w:document>
    XML
  end

  def header_table_xml
    rows = [
      [
        label_cell("INVOICE NO"),
        value_cell(invoice.invoice_number),
        label_cell("DATE"),
        value_cell(formatted_date(invoice.invoice_date))
      ],
      [
        label_cell("BUYER'S ORDER NO"),
        value_cell(invoice.buyer_order_number),
        label_cell("CURRENCY"),
        value_cell(invoice.currency.to_s.upcase)
      ],
      [
        label_cell("LUT NO"),
        value_cell(business.lut_number.presence || "-"),
        blank_cell,
        blank_cell
      ]
    ]

    table_xml(rows, widths: [ 1650, 2550, 1650, 2650 ])
  end

  def parties_table_xml
    rows = [
      [
        multiline_cell("EXPORTER", exporter_lines),
        multiline_cell("CONSIGNEE", consignee_lines)
      ],
      [
        multiline_cell("NOTIFY PARTY", notify_party_lines),
        multiline_cell("SHIPMENT / PAYMENT TERMS", origin_lines)
      ]
    ]

    table_xml(rows, widths: [ 4250, 4250 ], cell_padding: 60, font_size: 18)
  end

  def shipment_table_xml
    rows = [
      [ label_cell("PRE-CARRIAGE BY"), value_cell(invoice.pre_carriage_by), label_cell("COUNTRY OF ORIGIN OF GOODS"), value_cell(invoice.country_of_origin) ],
      [ label_cell("VESSEL NO"), value_cell(invoice.vessel_number), label_cell("PORT OF LOADING"), value_cell(invoice.port_of_loading) ],
      [ label_cell("PORT OF DISCHARGE"), value_cell(invoice.port_of_discharge), label_cell("FINAL DESTINATION"), value_cell(invoice.final_destination) ],
      [ label_cell("CONTAINER COUNT"), value_cell(invoice.number_of_containers), label_cell("CONTAINER NOS"), value_cell(container_summary.presence || "-") ]
    ]

    table_xml(rows, widths: [ 1650, 2550, 1650, 2650 ])
  end

  def goods_table_xml
    rows = [
      [
        header_cell("NO. OF\nCONTAINERS"),
        header_cell("NO'S & KIND OF\nPACKAGING"),
        header_cell("DESCRIPTION OF GOODS"),
        header_cell("HSN\nCODE"),
        header_cell("NET QTY\n(MT)"),
        header_cell("GROSS QTY\n(MT)"),
        header_cell("RATE(#{invoice.currency})"),
        header_cell("AMOUNT")
      ]
    ]

    invoice.invoice_items.each do |item|
      rows << [
        center_value_cell(item.package_count),
        value_cell(item.packaging_kind),
        value_cell(item.goods_description),
        value_cell(item.hsn_code),
        right_value_cell(formatted_quantity(item.quantity_mt)),
        right_value_cell(formatted_quantity(item.gross_quantity)),
        right_value_cell(formatted_amount(item.rate)),
        right_value_cell(formatted_amount(item.amount))
      ]
    end

    rows << [
      spanning_cell("TOTAL", 7, align: "right", bold: true),
      right_value_cell(money(invoice.total_amount), bold: true)
    ]

    table_xml(
      rows,
      widths: [ 560, 1240, 2210, 700, 760, 790, 700, 1490 ],
      header_fill: "E5E7EB",
      cell_padding: 45,
      font_size: 14
    )
  end

  def supporting_table_xml
    rows = [
      {
        cells: [
          multiline_cell("AMOUNT IN WORDS", [ amount_in_words ]),
          multiline_cell("BANK DETAILS", bank_lines)
        ]
      },
      {
        cells: [
          multiline_cell("DECLARATION", [ DECLARATION_TEXT ]),
          multiline_cell("FOR #{business.name.to_s.upcase}", signature_lines)
        ],
        height: 1200
      }
    ]

    table_xml(rows, widths: [ 4250, 4250 ], cell_padding: 60, font_size: 16)
  end

  def exporter_lines
    [
      business.name,
      business.address_line_1,
      business.address_line_2,
      [ business.city, business.state, business.pincode ].compact.reject(&:blank?).join(", "),
      business.country,
      "GST: #{business.gst_number}",
      "IEC: #{business.iec_number}"
    ]
  end

  def consignee_lines
    [
      invoice.consignee_name,
      invoice.consignee_address_line_1,
      invoice.consignee_address_line_2,
      invoice.consignee_city,
      invoice.consignee_country
    ]
  end

  def notify_party_lines
    [
      invoice.notify_party_name,
      invoice.notify_party_address_line_1,
      invoice.notify_party_address_line_2,
      invoice.notify_party_city,
      invoice.notify_party_country
    ]
  end

  def origin_lines
    [
      "MODE OF SHIPMENT: #{invoice.mode_of_shipment}",
      "PAYMENT TERMS: #{invoice.payment_terms}"
    ]
  end

  def bank_lines
    [
      "BANK NAME: #{bank_detail&.bank_name}",
      "ACCOUNT NO: #{bank_detail&.account_number}",
      "IFSC: #{bank_detail&.ifsc_code}",
      "BRANCH: #{bank_detail&.branch}",
      "SWIFT: #{bank_detail&.swift_code}"
    ]
  end

  def signature_lines
    [
      "",
      "AUTHORIZED SIGNATORY"
    ]
  end

  def container_summary
    invoice.invoice_containers.map(&:container_no).reject(&:blank?).join(", ")
  end

  def table_xml(rows, widths:, header_fill: nil, cell_padding: 60, font_size: 18)
    <<~XML
      <w:tbl>
        <w:tblPr>
          <w:tblW w:w="#{widths.sum}" w:type="dxa"/>
          <w:jc w:val="center"/>
          #{table_borders_xml}
          <w:tblCellMar>
            <w:top w:w="#{cell_padding}" w:type="dxa"/>
            <w:left w:w="#{cell_padding}" w:type="dxa"/>
            <w:bottom w:w="#{cell_padding}" w:type="dxa"/>
            <w:right w:w="#{cell_padding}" w:type="dxa"/>
          </w:tblCellMar>
        </w:tblPr>
        <w:tblGrid>
          #{widths.map { |width| %(<w:gridCol w:w="#{width}"/>) }.join}
        </w:tblGrid>
        #{rows.map.with_index { |row, index| table_row_xml(row, widths, header_fill: index.zero? ? header_fill : nil, font_size: font_size) }.join}
      </w:tbl>
    XML
  end

  def table_row_xml(row, widths, header_fill:, font_size:)
    cells = row.is_a?(Hash) ? row.fetch(:cells) : row
    height = row.is_a?(Hash) ? row[:height] : nil
    width_index = 0

    <<~XML
      <w:tr>
        #{height ? %(<w:trPr><w:trHeight w:val="#{height}" w:hRule="atLeast"/></w:trPr>) : ""}
        #{cells.map do |cell|
          span = cell.fetch(:span, 1)
          width = widths.slice(width_index, span).sum
          width_index += span
          table_cell_xml(cell, width, header_fill: header_fill, font_size: font_size)
        end.join}
      </w:tr>
    XML
  end

  def table_cell_xml(cell, width, header_fill:, font_size:)
    content = cell.fetch(:content, "")
    bold = cell.fetch(:bold, false)
    align = cell.fetch(:align, "left")
    shade = cell[:shade] || header_fill
    paragraph_xml_content =
      if cell[:title]
        titled_paragraph_xml(cell[:title], cell[:body], align: align, size: font_size)
      else
        paragraph_xml(content, bold: bold, align: align, size: font_size)
      end

    <<~XML
      <w:tc>
        <w:tcPr>
          <w:tcW w:w="#{width}" w:type="dxa"/>
          #{cell[:span].to_i > 1 ? %(<w:gridSpan w:val="#{cell[:span]}"/>) : ""}
          #{shade ? %(<w:shd w:val="clear" w:color="auto" w:fill="#{shade}"/>) : ""}
        </w:tcPr>
        #{paragraph_xml_content}
      </w:tc>
    XML
  end

  def multiline_cell(title, lines)
    normalized = lines.reject(&:blank?)
    { title: title.to_s.upcase, body: normalized.join("\n") }
  end

  def label_cell(text)
    { content: text.to_s.upcase, bold: true }
  end

  def value_cell(text)
    { content: text.presence || "-" }
  end

  def right_value_cell(text, bold: false)
    { content: text.presence || "-", align: "right", bold: bold }
  end

  def center_value_cell(text)
    { content: text.presence || "-", align: "center" }
  end

  def header_cell(text)
    { content: text.to_s.upcase, bold: true, align: "center" }
  end

  def blank_cell
    { content: "" }
  end

  def spanning_cell(text, span, align:, bold: false)
    { content: text.presence || "-", span: span, align: align, bold: bold }
  end

  def paragraph_xml(text, bold: false, align: nil, size: 18, spacing_after: 0)
    lines = text.to_s.split("\n", -1)
    runs = lines.map.with_index do |line, index|
      xml = text_run_xml(line, bold: bold, size: size)
      xml += "<w:r><w:br/></w:r>" if index < lines.length - 1
      xml
    end.join

    <<~XML
      <w:p>
        <w:pPr>
          #{align ? %(<w:jc w:val="#{align}"/>) : ""}
          <w:spacing w:after="#{spacing_after}"/>
        </w:pPr>
        #{runs}
      </w:p>
    XML
  end

  def titled_paragraph_xml(title, body, align:, size:)
    runs = [ text_run_xml(title.to_s, bold: true, size: size) ]
    unless body.to_s.empty?
      runs << "<w:r><w:br/></w:r>"
      body.to_s.split("\n", -1).each_with_index do |line, index|
        runs << text_run_xml(line, bold: false, size: size)
        runs << "<w:r><w:br/></w:r>" if index < body.to_s.split("\n", -1).length - 1
      end
    end

    <<~XML
      <w:p>
        <w:pPr>
          #{align ? %(<w:jc w:val="#{align}"/>) : ""}
          <w:spacing w:after="0"/>
        </w:pPr>
        #{runs.join}
      </w:p>
    XML
  end

  def text_run_xml(text, bold:, size:)
    <<~XML
      <w:r>
        <w:rPr>
          #{bold ? "<w:b/>" : ""}
          <w:sz w:val="#{size}"/>
          <w:szCs w:val="#{size}"/>
        </w:rPr>
        <w:t xml:space="preserve">#{escape_xml(text)}</w:t>
      </w:r>
    XML
  end

  def spacer(height: 120)
    paragraph_xml("", spacing_after: height)
  end

  def table_borders_xml
    <<~XML
      <w:tblBorders>
        <w:top w:val="single" w:sz="8" w:space="0" w:color="9CA3AF"/>
        <w:left w:val="single" w:sz="8" w:space="0" w:color="9CA3AF"/>
        <w:bottom w:val="single" w:sz="8" w:space="0" w:color="9CA3AF"/>
        <w:right w:val="single" w:sz="8" w:space="0" w:color="9CA3AF"/>
        <w:insideH w:val="single" w:sz="8" w:space="0" w:color="9CA3AF"/>
        <w:insideV w:val="single" w:sz="8" w:space="0" w:color="9CA3AF"/>
      </w:tblBorders>
    XML
  end

  def escape_xml(text)
    CGI.escapeHTML(text.to_s)
  end

  def formatted_date(value)
    value&.strftime("%d-%m-%Y").to_s
  end

  def formatted_quantity(value)
    decimal = BigDecimal(value.to_s)
    normalized = decimal.to_s("F").sub(/\.?0+\z/, "")
    normalized.presence || "0"
  rescue ArgumentError
    value.to_s
  end

  def formatted_amount(value)
    format("%.2f", value.to_f)
  end

  def money(value)
    "#{formatted_amount(value)} #{invoice.currency}"
  end

  def amount_in_words
    amount = BigDecimal(invoice.total_amount.to_s)
    whole = amount.truncate(0).to_i
    fraction = ((amount - whole) * 100).round(0).to_i
    words = "#{number_to_words(whole)} #{currency_name}"
    return "#{words} ONLY" if fraction.zero?

    "#{words} AND #{number_to_words(fraction)} CENTS ONLY"
  end

  def currency_name
    CURRENCY_NAMES.fetch(invoice.currency, invoice.currency.to_s.upcase)
  end

  def number_to_words(number)
    return "ZERO" if number.zero?

    scales = [
      [ 1_000_000_000, "BILLION" ],
      [ 1_000_000, "MILLION" ],
      [ 1_000, "THOUSAND" ],
      [ 100, "HUNDRED" ]
    ]
    ones = %w[ZERO ONE TWO THREE FOUR FIVE SIX SEVEN EIGHT NINE TEN ELEVEN TWELVE THIRTEEN FOURTEEN FIFTEEN SIXTEEN SEVENTEEN EIGHTEEN NINETEEN]
    tens = %w[ZERO TEN TWENTY THIRTY FORTY FIFTY SIXTY SEVENTY EIGHTY NINETY]

    convert = lambda do |n|
      return ones[n] if n < 20
      return "#{tens[n / 10]}#{(n % 10).zero? ? '' : " #{ones[n % 10]}"}" if n < 100

      scales.each do |scale_value, scale_name|
        next if n < scale_value

        quotient = n / scale_value
        remainder = n % scale_value
        prefix = "#{convert.call(quotient)} #{scale_name}"
        return remainder.zero? ? prefix : "#{prefix} #{convert.call(remainder)}"
      end
    end

    convert.call(number)
  end

  class SimpleZipArchive
    LOCAL_FILE_HEADER_SIGNATURE = 0x04034b50
    CENTRAL_DIRECTORY_SIGNATURE = 0x02014b50
    END_OF_CENTRAL_DIRECTORY_SIGNATURE = 0x06054b50
    VERSION = 20
    STORED_COMPRESSION = 0

    def self.build(entries)
      new(entries).build
    end

    def initialize(entries)
      @entries = entries
    end

    def build
      io = StringIO.new
      central_directory = +""
      offset = 0

      @entries.each do |path, contents|
        data = contents.b
        crc32 = Zlib.crc32(data)
        path_bytes = path.b
        local_header = [
          LOCAL_FILE_HEADER_SIGNATURE,
          VERSION,
          0,
          STORED_COMPRESSION,
          0,
          0,
          crc32,
          data.bytesize,
          data.bytesize,
          path_bytes.bytesize,
          0
        ].pack("VvvvvvVVVvv")

        io << local_header
        io << path_bytes
        io << data

        central_directory << [
          CENTRAL_DIRECTORY_SIGNATURE,
          VERSION,
          VERSION,
          0,
          STORED_COMPRESSION,
          0,
          0,
          crc32,
          data.bytesize,
          data.bytesize,
          path_bytes.bytesize,
          0,
          0,
          0,
          0,
          0,
          offset
        ].pack("VvvvvvvVVVvvvvvVV")
        central_directory << path_bytes

        offset += local_header.bytesize + path_bytes.bytesize + data.bytesize
      end

      central_directory_offset = io.length
      io << central_directory
      io << [
        END_OF_CENTRAL_DIRECTORY_SIGNATURE,
        0,
        0,
        @entries.size,
        @entries.size,
        central_directory.bytesize,
        central_directory_offset,
        0
      ].pack("VvvvvVVv")

      io.string
    end
  end
end

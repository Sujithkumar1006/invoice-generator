class InvoicePdf
  PAGE_MARGIN = 36
  DECLARATION_TEXT = "WE DECLARE THAT THiS INVOICE SHOWS THE ACTUAL PRICE OF THE GOODS DESCRiBED & THAT ALL PARTICULERS ARE TRUE & CORRECT.".freeze
  CURRENCY_NAMES = {
    "USD" => "Dollars",
    "INR" => "Rupees",
    "EUR" => "Euros",
    "GBP" => "Pounds"
  }.freeze

  def initialize(invoice)
    @invoice = invoice
    @business = invoice.business
    @bank_detail = @business.bank_detail
  end

  def render
    Prawn::Document.new(page_size: "A4", margin: PAGE_MARGIN) do |pdf|
      build(pdf)
    end.render
  end

  private

  attr_reader :invoice, :business, :bank_detail

  def build(pdf)
    header(pdf)
    parties(pdf)
    shipment_details(pdf)
    goods_table(pdf)
    supporting_details(pdf)
  end

  def header(pdf)
    pdf.text business.name, size: 18, style: :bold, align: :center
    pdf.move_down 8

    pdf.table(
      [
        [ "INVOICE NO", invoice.invoice_number, "DATE", formatted_date(invoice.invoice_date) ],
        [ "BUYER'S ORDER NO", invoice.buyer_order_number, "CURRENCY", invoice.currency ],
        [ "LUT NO", business.lut_number.presence || "-", "", "" ]
      ],
      width: pdf.bounds.width,
      cell_style: base_cell_style(pdf),
      column_widths: [ 110, 170, 110, pdf.bounds.width - 390 ]
    ) do
      cells.borders = [ :top, :bottom, :left, :right ]
      columns(0).font_style = :bold
      columns(2).font_style = :bold
    end
    pdf.move_down 8
  end

  def parties(pdf)
    pdf.table(
      [
        [ section_text("EXPORTER", exporter_lines), section_text("CONSIGNEE", consignee_lines) ],
        [ section_text("NOTIFY PARTY", notify_party_lines), section_text("SHIPMENT / PAYMENT TERMS", origin_lines) ]
      ],
      width: pdf.bounds.width,
      cell_style: base_cell_style(pdf).merge(valign: :top, padding: 8, size: 10)
    ) do
      cells.borders = [ :top, :bottom, :left, :right ]
    end

    pdf.move_down 8
  end

  def shipment_details(pdf)
    rows = [
      [ "PRE-CARRIAGE BY", invoice.pre_carriage_by, "COUNTRY OF ORIGIN OF GOODS", invoice.country_of_origin ],
      [ "VESSEL NO", invoice.vessel_number, "PORT OF LOADING", invoice.port_of_loading ],
      [ "PORT OF DISCHARGE", invoice.port_of_discharge, "FINAL DESTINATION", invoice.final_destination ],
      [ "CONTAINER COUNT", invoice.number_of_containers.to_s, "CONTAINER NOS", container_summary.presence || "-" ]
    ]

    pdf.table(
      rows,
      width: pdf.bounds.width,
      cell_style: base_cell_style(pdf),
      column_widths: [ 110, 170, 110, pdf.bounds.width - 390 ]
    ) do
      cells.borders = [ :top, :bottom, :left, :right ]
      columns(0).font_style = :bold
      columns(2).font_style = :bold
    end

    pdf.move_down 8
  end

  def goods_table(pdf)
    rows = invoice.invoice_items.map do |item|
      [
        item.package_count,
        item.packaging_kind,
        item.goods_description,
        item.hsn_code,
        formatted_quantity(item.quantity_mt),
        formatted_quantity(item.gross_quantity),
        formatted_amount(item.rate),
        formatted_amount(item.amount)
      ]
    end

    rows << [ { content: "Total", colspan: 7, align: :right, font_style: :bold }, money(invoice.total_amount) ]

    pdf.table(
      [ [ "NO. OF\nCONTAINERS", "NO'S & KIND OF\nPACKAGING", "DESCRIPTION OF GOODS", "HSN\nCODE", "NET QTY\n(MT)", "GROSS QTY\n(MT)", "RATE(#{invoice.currency})", "AMOUNT" ] ] + rows,
      header: true,
      cell_style: base_cell_style(pdf).merge(valign: :top, padding: 4, size: 8),
      column_widths: [ 65, 82, 100, 49, 45, 45, 48, 72 ]
    ) do
      row(0).font_style = :bold
      row(0).background_color = "E5E7EB"
      row(0).size = 7
      columns(0).align = :center
      columns(4..7).align = :right
      row(-1).columns(0).borders = [ :top, :bottom, :left ]
      row(-1).columns(1).borders = [ :top, :bottom, :right ]
      row(-1).columns(1).align = :right
    end

    pdf.move_down 14
  end

  def supporting_details(pdf)
    pdf.table(
      [
        [ section_text("AMOUNT IN WORDS", [ amount_in_words ]), section_text("BANK DETAILS", bank_lines) ],
        [ section_text("DECLARATION", [ DECLARATION_TEXT ]), section_text("FOR #{business.name.upcase}", signature_lines) ]
      ],
      width: pdf.bounds.width,
      cell_style: base_cell_style(pdf).merge(valign: :top, padding: 8)
    ) do
      cells.borders = [ :top, :bottom, :left, :right ]
      row(1).height = 120
    end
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
      "AUTHORIZED SIGNATORY"
    ]
  end

  def container_summary
    invoice.invoice_containers.map(&:container_no).reject(&:blank?).join(", ")
  end

  def section_text(title, lines)
    "<b>#{title}</b>\n#{lines.reject(&:blank?).join("\n")}"
  end

  def formatted_date(value)
    value&.strftime("%d-%m-%Y").to_s
  end

  def money(value)
    "#{formatted_amount(value)} #{invoice.currency}"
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

  def amount_in_words
    amount = BigDecimal(invoice.total_amount.to_s)
    whole = amount.truncate(0).to_i
    fraction = ((amount - whole) * 100).round(0).to_i
    words = "#{number_to_words(whole)} #{currency_name}"
    return "#{words} Only" if fraction.zero?

    "#{words} and #{number_to_words(fraction)} Cents Only"
  end

  def currency_name
    CURRENCY_NAMES.fetch(invoice.currency, invoice.currency)
  end

  def number_to_words(number)
    return "Zero" if number.zero?

    scales = [
      [ 1_000_000_000, "Billion" ],
      [ 1_000_000, "Million" ],
      [ 1_000, "Thousand" ],
      [ 100, "Hundred" ]
    ]
    ones = %w[Zero One Two Three Four Five Six Seven Eight Nine Ten Eleven Twelve Thirteen Fourteen Fifteen Sixteen Seventeen Eighteen Nineteen]
    tens = %w[Zero Ten Twenty Thirty Forty Fifty Sixty Seventy Eighty Ninety]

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

  def base_cell_style(pdf)
    {
      inline_format: true,
      size: 9,
      padding: 6,
      border_width: 0.5,
      border_color: "9CA3AF",
      overflow: :shrink_to_fit,
      min_font_size: 12
    }
  end
end

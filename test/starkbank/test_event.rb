# frozen_string_literal: true

require_relative('../test_helper.rb')

describe(StarkBank::Event, '#event#') do
  it 'query' do
    events = StarkBank::Event.query(limit: 101).to_a
    expect(events.length).must_equal(101)
    events.each do |event|
      expect(event.id).wont_be_nil
      expect(event.log).wont_be_nil
    end
  end

  it 'page' do
    ids = []
    cursor = nil
    events = nil
    (0..1).step(1) do
      events, cursor = StarkBank::Event.page(limit: 5, cursor: cursor)
      events.each do |event|
        expect(ids).wont_include(event.id)
        ids << event.id
      end
      break if cursor.nil?
    end
    expect(ids.length).must_equal(10)
  end

  it 'query and attempt' do
    events = StarkBank::Event.query(limit: 2, is_delivered: false).to_a
    expect(events.length).must_equal(2)
    events.each do |event|
      expect(event.id).wont_be_nil
      expect(event.log).wont_be_nil
      attempts = StarkBank::Event::Attempt.query(event_ids: [event.id], limit: 1).to_a
      attempts.each do |attempt|
        attempt_get = StarkBank::Event::Attempt.get(attempt.id)
        expect(attempt_get.id).must_equal(attempt.id)
      end
    end
  end

  it 'query, get, update and delete' do
    event = StarkBank::Event.query(limit: 100, is_delivered: false).to_a.sample
    expect(event.is_delivered).must_equal(false)
    get_event = StarkBank::Event.get(event.id)
    expect(event.id).must_equal(get_event.id)
    update_event = StarkBank::Event.update(event.id, is_delivered: true)
    expect(update_event.id).must_equal(event.id)
    expect(update_event.is_delivered).must_equal(true)
    delete_event = StarkBank::Event.delete(event.id)
    expect(delete_event.id).must_equal(event.id)
  end

  it 'parse with right signature' do
    _no_cache_event = StarkBank::Event.parse(
      content: '{"event": {"attempt": 0, "created": "2026-12-18T19:51:53.538191+00:00", "delivered": null, "deliveredTo": [], "dependencyId": null, "id": "4674945324417024", "log": {"authentication": "", "created": "2026-12-18T19:50:20.462731+00:00", "errors": [], "id": "5865910508191744", "invoice": {"amount": 12591, "brcode": "00020101021226890014br.gov.bcb.pix2567brcode-h.sandbox.starkinfra.com/v2/7162a22bb40142a8a2b7f96a889e0b735204000053039865802BR5925Empresa Mock 20018183 Ltd6009Sao Paulo62070503***6304D97C", "created": "2026-12-18T19:50:20.457191+00:00", "descriptions": [], "discountAmount": 0, "discounts": [], "displayDescription": "", "due": "2026-12-20T19:50:20.073155+00:00", "expiration": 1, "fee": 0, "fine": 0.0, "fineAmount": 0, "id": "4740010601349120", "interest": 0.0, "interestAmount": 0, "link": "https://starkv2.sandbox.starkbank.com/invoicelink/7162a22bb40142a8a2b7f96a889e0b73", "metadata": {}, "name": "Sim", "nominalAmount": 12591, "pdf": "https://sandbox.api.starkbank.com/v2/invoice/7162a22bb40142a8a2b7f96a889e0b73.pdf", "reversalDisplayDescription": "", "rules": [], "splits": [], "status": "created", "tags": [], "taxId": "883.444.530-97", "transactionIds": [], "updated": "2026-12-18T19:50:24.635742+00:00"}, "type": "created"}, "nextAttemptTime": "2026-12-18T19:51:53.538191+00:00", "subscription": "invoice", "workspaceId": "6341320293482496"}}',
      signature: 'MEUCIEswQEcczGFzK6GUYodbxPnI9/7NhTWNImlCzxw40b5TAiEA+6Qhkcd1JhSHMAaCSIdPRL6sUb7V1gu/Y1pwKzMus5A='
    )
    event = StarkBank::Event.parse(
      content: '{"event": {"attempt": 0, "created": "2026-12-18T19:51:53.538191+00:00", "delivered": null, "deliveredTo": [], "dependencyId": null, "id": "4674945324417024", "log": {"authentication": "", "created": "2026-12-18T19:50:20.462731+00:00", "errors": [], "id": "5865910508191744", "invoice": {"amount": 12591, "brcode": "00020101021226890014br.gov.bcb.pix2567brcode-h.sandbox.starkinfra.com/v2/7162a22bb40142a8a2b7f96a889e0b735204000053039865802BR5925Empresa Mock 20018183 Ltd6009Sao Paulo62070503***6304D97C", "created": "2026-12-18T19:50:20.457191+00:00", "descriptions": [], "discountAmount": 0, "discounts": [], "displayDescription": "", "due": "2026-12-20T19:50:20.073155+00:00", "expiration": 1, "fee": 0, "fine": 0.0, "fineAmount": 0, "id": "4740010601349120", "interest": 0.0, "interestAmount": 0, "link": "https://starkv2.sandbox.starkbank.com/invoicelink/7162a22bb40142a8a2b7f96a889e0b73", "metadata": {}, "name": "Sim", "nominalAmount": 12591, "pdf": "https://sandbox.api.starkbank.com/v2/invoice/7162a22bb40142a8a2b7f96a889e0b73.pdf", "reversalDisplayDescription": "", "rules": [], "splits": [], "status": "created", "tags": [], "taxId": "883.444.530-97", "transactionIds": [], "updated": "2026-12-18T19:50:24.635742+00:00"}, "type": "created"}, "nextAttemptTime": "2026-12-18T19:51:53.538191+00:00", "subscription": "invoice", "workspaceId": "6341320293482496"}}',
      signature: 'MEUCIEswQEcczGFzK6GUYodbxPnI9/7NhTWNImlCzxw40b5TAiEA+6Qhkcd1JhSHMAaCSIdPRL6sUb7V1gu/Y1pwKzMus5A='
    )
    expect(event.log).wont_be_nil
  end

  it 'parse with wrong signature' do
    begin
      StarkBank::Event.parse(
        content: '{"event": {"attempt": 0, "created": "2026-12-18T19:51:53.538191+00:00", "delivered": null, "deliveredTo": [], "dependencyId": null, "id": "4674945324417024", "log": {"authentication": "", "created": "2026-12-18T19:50:20.462731+00:00", "errors": [], "id": "5865910508191744", "invoice": {"amount": 12591, "brcode": "00020101021226890014br.gov.bcb.pix2567brcode-h.sandbox.starkinfra.com/v2/7162a22bb40142a8a2b7f96a889e0b735204000053039865802BR5925Empresa Mock 20018183 Ltd6009Sao Paulo62070503***6304D97C", "created": "2026-12-18T19:50:20.457191+00:00", "descriptions": [], "discountAmount": 0, "discounts": [], "displayDescription": "", "due": "2026-12-20T19:50:20.073155+00:00", "expiration": 1, "fee": 0, "fine": 0.0, "fineAmount": 0, "id": "4740010601349120", "interest": 0.0, "interestAmount": 0, "link": "https://starkv2.sandbox.starkbank.com/invoicelink/7162a22bb40142a8a2b7f96a889e0b73", "metadata": {}, "name": "Sim", "nominalAmount": 12591, "pdf": "https://sandbox.api.starkbank.com/v2/invoice/7162a22bb40142a8a2b7f96a889e0b73.pdf", "reversalDisplayDescription": "", "rules": [], "splits": [], "status": "created", "tags": [], "taxId": "883.444.530-97", "transactionIds": [], "updated": "2026-12-18T19:50:24.635742+00:00"}, "type": "created"}, "nextAttemptTime": "2026-12-18T19:51:53.538191+00:00", "subscription": "invoice", "workspaceId": "6341320293482496"}}',
        signature: 'MEUCIQDOpo1j+V40DNZK2URL2786UQK/8mDXon9ayEd8U0/l7AIgYXtIZJBTs8zCRR3vmted6Ehz/qfw1GRut/eYyvf1yOk='
      )
    rescue StarkBank::Error::InvalidSignatureError
    else
      raise(StandardError, 'invalid signature was not detected')
    end
  end

  it 'parse with malformed signature' do
    begin
      StarkBank::Event.parse(
        content: '{"event": {"attempt": 0, "created": "2026-12-18T19:51:53.538191+00:00", "delivered": null, "deliveredTo": [], "dependencyId": null, "id": "4674945324417024", "log": {"authentication": "", "created": "2026-12-18T19:50:20.462731+00:00", "errors": [], "id": "5865910508191744", "invoice": {"amount": 12591, "brcode": "00020101021226890014br.gov.bcb.pix2567brcode-h.sandbox.starkinfra.com/v2/7162a22bb40142a8a2b7f96a889e0b735204000053039865802BR5925Empresa Mock 20018183 Ltd6009Sao Paulo62070503***6304D97C", "created": "2026-12-18T19:50:20.457191+00:00", "descriptions": [], "discountAmount": 0, "discounts": [], "displayDescription": "", "due": "2026-12-20T19:50:20.073155+00:00", "expiration": 1, "fee": 0, "fine": 0.0, "fineAmount": 0, "id": "4740010601349120", "interest": 0.0, "interestAmount": 0, "link": "https://starkv2.sandbox.starkbank.com/invoicelink/7162a22bb40142a8a2b7f96a889e0b73", "metadata": {}, "name": "Sim", "nominalAmount": 12591, "pdf": "https://sandbox.api.starkbank.com/v2/invoice/7162a22bb40142a8a2b7f96a889e0b73.pdf", "reversalDisplayDescription": "", "rules": [], "splits": [], "status": "created", "tags": [], "taxId": "883.444.530-97", "transactionIds": [], "updated": "2026-12-18T19:50:24.635742+00:00"}, "type": "created"}, "nextAttemptTime": "2026-12-18T19:51:53.538191+00:00", "subscription": "invoice", "workspaceId": "6341320293482496"}}',
        signature: 'something is definitely wrong'
      )
    rescue StarkBank::Error::InvalidSignatureError
    else
      raise(StandardError, 'malformed signature was not detected')
    end
  end
end

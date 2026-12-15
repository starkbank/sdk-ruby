# frozen_string_literal: true

require_relative('../test_helper.rb')
require_relative('../example_generator.rb')
require('minitest/mock')

describe(StarkBank::BoletoLink, '#boleto-link#') do
  customer_id = nil

  before do
    customer_id ||= StarkBank::BoletoCustomer.query(limit: 1).to_a[0].id
  end

  it 'create' do
    link = StarkBank::BoletoLink.create(customer_id)
    expect(link.id).must_match(/\A[0-9a-f]{32}\z/)
    expect(link.url.end_with?("/boletolink/#{link.id}")).must_equal(true)
  end

  it 'create twice' do
    first = StarkBank::BoletoLink.create(customer_id)
    second = StarkBank::BoletoLink.create(customer_id)
    expect(second.id).must_equal(first.id)
    expect(second.url).must_equal(first.url)
  end

  it 'create invalid customer' do
    error = expect { StarkBank::BoletoLink.create('0') }.must_raise(StarkCore::Error::InputErrors)
    expect(error.errors.map(&:code)).must_include('invalidCustomer')
  end

  it 'create invalid email' do
    error = expect { StarkBank::BoletoLink.create(customer_id, emails: ['not-an-email']) }.must_raise(StarkCore::Error::InputErrors)
    expect(error.errors.map(&:code)).must_include('invalidEmail')
  end

  it 'create without emails sends no emails key' do
    captured = nil
    fake = Struct.new(:json).new({ 'sharedlink' => { 'id' => 'a' * 32, 'url' => 'x' } })
    StarkBank::Utils::Rest.stub(:post_raw, ->(**args) { captured = args; fake }) do
      StarkBank::BoletoLink.create(customer_id)
    end
    expect(captured[:payload].key?(:emails)).must_equal(false)
    expect(captured[:payload][:customerId]).must_equal(customer_id)
  end
end

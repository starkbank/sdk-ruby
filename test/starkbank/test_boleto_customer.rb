# frozen_string_literal: true

require_relative('../test_helper.rb')
require_relative('../example_generator.rb')

describe(StarkBank::BoletoCustomer, '#boleto-customer#') do
  it 'query' do
    first = StarkBank::BoletoCustomer.query(limit: 1).to_a[0]
    customers = StarkBank::BoletoCustomer.query(tax_id: first.tax_id, limit: 10).to_a
    customers.each { |customer| expect(customer.tax_id).must_equal(first.tax_id) }
    expect(customers.map(&:id)).must_include(first.id)
  end

  it 'page' do
    first = StarkBank::BoletoCustomer.query(limit: 1).to_a[0]
    customers, = StarkBank::BoletoCustomer.page(tax_id: first.tax_id, limit: 10)
    customers.each { |customer| expect(customer.tax_id).must_equal(first.tax_id) }
    expect(customers.map(&:id)).must_include(first.id)
  end

  it 'page cursor has unique ids' do
    ids = []
    cursor = nil
    (0..1).step(1) do
      customers, cursor = StarkBank::BoletoCustomer.page(limit: 2, cursor: cursor)
      customers.each do |customer|
        expect(ids).wont_include(customer.id)
        ids << customer.id
      end
      break if cursor.nil?
    end
  end

  it 'get' do
    customer = StarkBank::BoletoCustomer.query(limit: 1).to_a[0]
    got = StarkBank::BoletoCustomer.get(customer.id)
    expect(got.id).must_equal(customer.id)
    expect(got.name).must_equal(customer.name)
    expect(got.tax_id).must_equal(customer.tax_id)
    expect(got.charge_count).wont_be_nil
  end

  it 'get invalid' do
    error = expect { StarkBank::BoletoCustomer.get('0') }.must_raise(StarkCore::Error::InputErrors)
    expect(error.errors.map(&:code)).must_include('invalidCustomer')
  end
end

# frozen_string_literal: true

require_relative('../test_helper.rb')
require_relative('../example_generator.rb')

describe(StarkBank::BoletoCustomer, '#boleto-customer#') do
  it 'query' do
    boleto = StarkBank::Boleto.create([ExampleGenerator.boleto_example])[0]
    customers = StarkBank::BoletoCustomer.query(tax_id: boleto.tax_id, limit: 10).to_a
    expect(customers.length).must_equal(1)
    expect(customers[0].tax_id).must_equal(boleto.tax_id)
    expect(customers[0].id).wont_be_nil
    expect(customers[0].id).wont_be_empty
  end

  it 'page' do
    ids = []
    cursor = nil
    (0..1).step(1) do
      customers, cursor = StarkBank::BoletoCustomer.page(limit: 2, cursor: cursor)
      expect(customers.length).must_equal(2)
      customers.each do |customer|
        expect(ids).wont_include(customer.id)
        ids << customer.id
      end
      break if cursor.nil?
    end
    expect(ids.length).must_equal(4)
  end

  it 'get' do
    customer = StarkBank::BoletoCustomer.query(limit: 1).to_a[0]
    got = StarkBank::BoletoCustomer.get(customer.id)
    expect(got.id).must_equal(customer.id)
    expect(got.name).must_equal(customer.name)
    expect(got.tax_id).must_equal(customer.tax_id)
  end

  it 'get invalid' do
    error = expect { StarkBank::BoletoCustomer.get('0') }.must_raise(StarkCore::Error::InputErrors)
    expect(error.errors.map(&:code)).must_include('invalidCustomer')
  end
end

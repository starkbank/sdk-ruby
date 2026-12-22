# frozen_string_literal: true

require_relative('../test_helper.rb')
require_relative('../example_generator.rb')

describe(StarkBank::Balance, '#balance#') do
  it 'get balance' do
    balance = StarkBank::Balance.get
    expect(balance.id).wont_be_nil
    expect(balance.amount).wont_be_nil
    expect(balance.currency).wont_be_nil
    expect(balance.updated).wont_be_nil
  end

  it 'get balance with api client' do
    balance = StarkBank::Balance.get(user: ExampleGenerator.api_client_example)
    expect(balance.id).wont_be_nil
    expect(balance.amount).wont_be_nil
    expect(balance.currency).wont_be_nil
    expect(balance.updated).wont_be_nil
  end
end

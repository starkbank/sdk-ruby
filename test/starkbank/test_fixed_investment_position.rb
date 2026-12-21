# frozen_string_literal: true

require_relative('../test_helper.rb')
require_relative('../utils/fixed_investment_fixture.rb')

describe(StarkBank::FixedInvestment::Position, '#fixed_investment/position#') do
  helper = FixedInvestmentFixture

  def assert_position(position)
    expect(position).must_be_kind_of(StarkBank::FixedInvestment::Position)
    amounts = [
      position.initial_nominal_amount,
      position.deposited_amount,
      position.withdrawn_amount,
      position.yield_amount,
      position.final_nominal_amount,
      position.ir_preview,
      position.regressive_and_fee_preview
    ]
    expect(amounts.length).must_equal(7)
    amounts.each { |amount| expect(amount).must_be_kind_of(Integer) }
  end

  it 'position' do
    helper.retry_read do
      assert_position(StarkBank::FixedInvestment.position(after: Date.today - 30, before: Date.today))
    end
  end

  it 'position with string dates' do
    helper.retry_read do
      position = StarkBank::FixedInvestment.position(
        after: (Date.today - 30).strftime('%Y-%m-%d'),
        before: Date.today.strftime('%Y-%m-%d')
      )
      assert_position(position)
    end
  end
end

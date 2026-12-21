# frozen_string_literal: true

require_relative('../test_helper.rb')
require_relative('../utils/fixed_investment_fixture.rb')

describe(StarkBank::FixedInvestment::Log, '#fixed_investment/log#') do
  helper = FixedInvestmentFixture

  it 'query by investment ids' do
    helper.retry_read do
      investment_ids = StarkBank::FixedInvestment::Log.query(limit: 10).map { |log| log.investment.id }.uniq
      expect(investment_ids.length).must_be(:>, 0)
      count = 0
      StarkBank::FixedInvestment::Log.query(limit: 50, investment_ids: investment_ids).each do |log|
        expect(log).must_be_kind_of(StarkBank::FixedInvestment::Log)
        expect(log.investment).must_be_kind_of(StarkBank::FixedInvestment)
        expect(investment_ids).must_include(log.investment.id)
        expect(log.created).wont_be_nil
        count += 1
      end
      expect(count).must_be(:>, 0)
    end
  end

  it 'withdrawn amounts' do
    helper.retry_read do
      log = StarkBank::FixedInvestment::Log.query(limit: 100).find { |candidate| candidate.type == 'withdrawn' }
      skip('no withdrawn log in the last 100 logs') if log.nil?
      taxes = (log.taxes || []).sum { |tax| tax['amount'] }
      expect(log.transaction_id).wont_be_nil
      expect(log.transaction_amount).must_equal(log.withdrawn_invested_amount + log.yield_amount - taxes)
    end
  end

  it 'page' do
    helper.retry_read do
      ids = []
      cursor = nil
      2.times do
        logs, cursor = StarkBank::FixedInvestment::Log.page(limit: 2, cursor: cursor)
        logs.each do |log|
          expect(ids).wont_include(log.id)
          ids << log.id
        end
        break if cursor.nil?
      end
      expect(ids.length).must_be(:>, 0)
    end
  end

  it 'get' do
    helper.retry_read do
      count = 0
      StarkBank::FixedInvestment::Log.query(limit: 1).each do |listed|
        log = StarkBank::FixedInvestment::Log.get(listed.id)
        expect(log.id).must_equal(listed.id)
        expect(log.investment).must_be_kind_of(StarkBank::FixedInvestment)
        count += 1
      end
      expect(count).must_be(:>, 0)
    end
  end

  it 'get invalid id' do
    helper.retry_read do
      expect { StarkBank::FixedInvestment::Log.get('123') }.must_raise(StarkCore::Error::InputErrors)
    end
  end
end

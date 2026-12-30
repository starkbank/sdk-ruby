# frozen_string_literal: true

require_relative('../test_helper.rb')
require_relative('../example_generator.rb')
require_relative('../utils/fixed_investment_fixture.rb')

describe(StarkBank::FixedInvestment, '#fixed_investment#') do
  helper = FixedInvestmentFixture

  it 'create' do
    investments = StarkBank::FixedInvestment.create([ExampleGenerator.fixed_investment_example(amount: 100_000)])
    begin
      expect(investments.length).must_equal(1)
      investments.each do |investment|
        expect(investment.id).wont_be_nil
        expect(investment).must_be_kind_of(StarkBank::FixedInvestment)
        expect(investment.nominal_amount).must_equal(100_000)
        expect(%w[processing active]).must_include(investment.status)
        expect(investment.due).wont_be_nil
        expect(investment.created).wont_be_nil
        expect(investment.start_date).must_match(/\A\d{4}-\d{2}-\d{2}\z/)
      end
    ensure
      investments.each { |investment| helper.withdraw_all(investment.id) }
    end
  end

  it 'create below minimum' do
    investment = ExampleGenerator.fixed_investment_example(amount: 99_999)
    expect { StarkBank::FixedInvestment.create([investment]) }.must_raise(StarkCore::Error::InputErrors)
  end

  it 'query after and before' do
    helper.retry_read do
      before = Date.today
      after = before - 30
      investments = StarkBank::FixedInvestment.query(after: after, before: before, limit: 10).to_a
      investments.each do |investment|
        expect(investment).must_be_kind_of(StarkBank::FixedInvestment)
        expect(investment.created.to_date).must_be(:>=, after)
        expect(investment.created.to_date).must_be(:<=, before + 1)
      end
    end
  end

  it 'query status list' do
    helper.retry_read do
      status = %w[active voided]
      StarkBank::FixedInvestment.query(status: status, limit: 10).each do |investment|
        expect(status).must_include(investment.status)
      end
    end
  end

  it 'page' do
    helper.retry_read do
      ids = []
      cursor = nil
      2.times do
        investments, cursor = StarkBank::FixedInvestment.page(limit: 2, cursor: cursor)
        investments.each do |investment|
          expect(ids).wont_include(investment.id)
          ids << investment.id
        end
        break if cursor.nil?
      end
      expect(ids.length).must_be(:>, 0)
    end
  end

  it 'get' do
    helper.retry_read do
      count = 0
      StarkBank::FixedInvestment.query(limit: 1).each do |listed|
        investment = StarkBank::FixedInvestment.get(listed.id)
        expect(investment.id).must_equal(listed.id)
        expect(investment.updated).wont_be_nil
        expect(investment.start_date).must_match(/\A\d{4}-\d{2}-\d{2}\z/)
        count += 1
      end
      expect(count).must_be(:>, 0)
    end
  end

  it 'get invalid id' do
    helper.retry_read do
      expect { StarkBank::FixedInvestment.get('123') }.must_raise(StarkCore::Error::InputErrors)
    end
  end

  it 'patch partial' do
    investment = helper.create_active_investment(200_000)
    begin
      patched = StarkBank::FixedInvestment.patch([{ id: investment.id, amount: 100_000 }])
      expect(patched.length).must_equal(1)
      expect(patched[0]).must_be_kind_of(StarkBank::FixedInvestment)
      expect(patched[0].id).must_equal(investment.id)
      expect(patched[0].amount).must_equal(100_000)
      expect(patched[0].status).must_equal('active')
    ensure
      helper.withdraw_all(investment.id)
    end
  end

  it 'patch full' do
    investment = helper.create_active_investment(100_000)
    patched = StarkBank::FixedInvestment.patch([{ id: investment.id, amount: 0 }])
    expect(patched[0].id).must_equal(investment.id)
    helper.wait_for_status(investment.id, 'voided')
  end

  it 'patch full multiple' do
    created = StarkBank::FixedInvestment.create(Array.new(2) { ExampleGenerator.fixed_investment_example(amount: 100_000) })
    ids = created.map(&:id)
    ids.each { |id| helper.wait_for_status(id, 'active') }
    patched = StarkBank::FixedInvestment.patch(ids.map { |id| { id: id, amount: 0 } })
    expect(patched.map(&:id).sort).must_equal(ids.sort)
    ids.each { |id| helper.wait_for_status(id, 'voided') }
  end

  it 'patch remaining below minimum' do
    investment = helper.create_active_investment(100_000)
    begin
      expect {
        StarkBank::FixedInvestment.patch([{ id: investment.id, amount: 50_000 }])
      }.must_raise(StarkCore::Error::InputErrors)
      expect(StarkBank::FixedInvestment.get(investment.id).amount).must_equal(investment.amount)
    ensure
      helper.withdraw_all(investment.id)
    end
  end

  it 'patch withdrawn below minimum' do
    investment = helper.create_active_investment(200_000)
    begin
      expect {
        StarkBank::FixedInvestment.patch([{ id: investment.id, amount: investment.amount - 50_000 }])
      }.must_raise(StarkCore::Error::InputErrors)
      expect(StarkBank::FixedInvestment.get(investment.id).amount).must_equal(investment.amount)
    ensure
      helper.withdraw_all(investment.id)
    end
  end

  it 'patch invalid id' do
    expect {
      StarkBank::FixedInvestment.patch([{ id: '123', amount: 0 }])
    }.must_raise(StarkCore::Error::InputErrors)
  end
end

# frozen_string_literal: true

require('net/http')
require_relative('../test_helper.rb')
require_relative('../example_generator.rb')

module FixedInvestmentFixture
  MAX_POLLS = 24
  POLL_SECONDS = 5
  MAX_READ_ATTEMPTS = 3

  def self.create_active_investment(amount)
    investment = StarkBank::FixedInvestment.create([ExampleGenerator.fixed_investment_example(amount: amount)])[0]
    wait_for_status(investment.id, 'active')
  end

  def self.withdraw_all(id)
    # a processing investment cannot be withdrawn, so the withdrawal waits for it to become active first
    wait_for_status(id, 'active')
    wait_for_withdrawals(id)
    StarkBank::FixedInvestment.patch([{ id: id, amount: 0 }])
  end

  def self.wait_for_withdrawals(id)
    # a withdrawal keeps the investment 'active' while it is processed, and the API rejects a new withdrawal with
    # invalidRequest until it ends, so a pending one is a 'withdrawing' log not yet matched by a 'withdrawn' log
    MAX_POLLS.times do
      reached, pending = attempt { pending_withdrawals(id) }
      return if reached && pending <= 0

      sleep(POLL_SECONDS)
    end
    raise("investment #{id} still had a pending withdrawal after #{MAX_POLLS} polls")
  end

  def self.wait_for_status(id, status)
    # investments change status asynchronously, ~25s in sandbox for both 'active' and 'voided'; the limit counts
    # polls instead of wall-clock time so that one stalled connection does not use up the whole wait
    MAX_POLLS.times do
      reached, investment = attempt { StarkBank::FixedInvestment.get(id) }
      return investment if reached && investment.status == status

      sleep(POLL_SECONDS)
    end
    raise("investment #{id} did not reach #{status} in #{MAX_POLLS} polls")
  end

  def self.retry_read(&read)
    # read-only tests have no side effects, so a connection that never opened only means running them again;
    # tests that create or patch never go through here, since repeating them could duplicate a write
    (MAX_READ_ATTEMPTS - 1).times do
      reached, result = attempt(&read)
      return result if reached
    end
    read.call
  end

  def self.attempt
    # the core sets no connect timeout, so Net::HTTP gives up after its 60s open_timeout and raises Net::OpenTimeout
    # before any byte is sent (sandbox connections sometimes never open); a timeout while reading the response is a
    # different error and is not retried, since the request may have been delivered
    return [true, yield]
  rescue Net::OpenTimeout
    puts("\n\t\tsandbox unreachable, retrying")
    return [false, nil]
  end

  def self.pending_withdrawals(id)
    logs = StarkBank::FixedInvestment::Log.query(investment_ids: [id]).to_a
    logs.count { |log| log.type == 'withdrawing' } - logs.count { |log| log.type == 'withdrawn' }
  end

  private_class_method(:attempt, :pending_withdrawals)
end

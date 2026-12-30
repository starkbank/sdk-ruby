# frozen_string_literal: true

require('starkcore')
require_relative('../utils/rest')


module StarkBank
  # # FixedInvestment object
  #
  # A FixedInvestment applies your account balance in a digital fixed income product indexed to the CDI.
  # When you initialize a FixedInvestment, the entity will not be automatically
  # created in the Stark Bank API. The 'create' function sends the objects
  # to the Stark Bank API and returns the list of created objects.
  # Investments can be created at any time, but they only start to yield on the same day when created
  # on a business day from 10 AM to 5 PM, Brasília time (GMT-3). Investments created outside this window
  # start to yield on the next business day. The minimum amount to be invested is 100000 (= R$ 1,000.00),
  # and a partial withdrawal must leave at least 100000 (= R$ 1,000.00) in the investment.
  #
  # ## Parameters (required):
  # - amount [integer]: amount available in the investment in cents. It changes with the yield, the taxes and every withdrawal. ex: 101360 (= R$ 1,013.60)
  # - type [string]: investment type. Options: 'deposit' (uses the account balance)
  #
  # ## Parameters (optional):
  # - due [DateTime, Time or string, default nil]: due datetime of the investment. If not informed, it is set by Stark Bank. ex: DateTime.new(2027, 11, 13, 9, 30, 0, 0)
  # - tags [list of strings, default nil]: list of strings for reference when searching for investments. ex: ['reserve', 'monthly']
  #
  # ## Attributes (return-only):
  # - id [string]: unique id returned when the FixedInvestment is created. ex: '5656565656565656'
  # - nominal_amount [integer]: amount originally invested in cents. It does not change after withdrawals. ex: 100000 (= R$ 1,000.00)
  # - yield_amount [integer]: gross yield of the investment in cents. ex: 1754 (= R$ 17.54)
  # - tax [integer]: total amount of taxes in cents, the sum of the amounts in taxes. ex: 394 (= R$ 3.94)
  # - taxes [list of hashes]: list of taxes with type and amount. ex: [{ 'type' => 'ir', 'amount' => 394 }]
  # - start_date [string]: date the investment starts to yield. ex: '2025-02-13'
  # - interest [float]: percentage of the index paid by the investment. ex: 100 (= 100% of the CDI)
  # - interest_type [string]: index the investment yields over. ex: 'cdi'
  # - status [string]: current FixedInvestment status. ex: 'processing', 'active', 'failed' or 'voided'
  # - transactions [list of hashes]: ledger transactions linked to the investment. The first one is the deposit into the investment, and each following one is a withdrawal. ex: [{ 'id' => '5656565656565656' }]
  # - created [DateTime]: creation datetime for the FixedInvestment. ex: DateTime.new(2020, 3, 10, 10, 30, 0, 0)
  # - updated [DateTime]: latest update datetime for the FixedInvestment. ex: DateTime.new(2020, 3, 10, 10, 30, 0, 0)
  class FixedInvestment < StarkCore::Utils::Resource
    attr_reader :amount, :type, :due, :tags, :id, :nominal_amount, :yield_amount, :tax, :taxes, :start_date, :interest, :interest_type, :status, :transactions, :created, :updated
    def initialize(
      amount:, type:, due: nil, tags: nil, id: nil, nominal_amount: nil, yield_amount: nil, tax: nil, taxes: nil,
      start_date: nil, interest: nil, interest_type: nil, status: nil, transactions: nil, created: nil, updated: nil
    )
      super(id)
      @amount = amount
      @type = type
      @due = StarkCore::Utils::Checks.check_datetime(due)
      @tags = tags
      @nominal_amount = nominal_amount
      @yield_amount = yield_amount
      @tax = tax
      @taxes = taxes
      @start_date = start_date
      @interest = interest
      @interest_type = interest_type
      @status = status
      @transactions = transactions
      @created = StarkCore::Utils::Checks.check_datetime(created)
      @updated = StarkCore::Utils::Checks.check_datetime(updated)
    end

    # # Create FixedInvestments
    #
    # Send a list of FixedInvestment objects for creation in the Stark Bank API
    #
    # ## Parameters (required):
    # - investments [list of FixedInvestment objects]: list of FixedInvestment objects to be created in the API
    #
    # ## Parameters (optional):
    # - user [Organization/Project object]: Organization or Project object. Not necessary if StarkBank.user was set before function call
    #
    # ## Return:
    # - list of FixedInvestment objects with updated attributes
    def self.create(investments, user: nil)
      StarkBank::Utils::Rest.post(entities: investments, user: user, **resource)
    end

    # # Retrieve a specific FixedInvestment
    #
    # Receive a single FixedInvestment object previously created in the Stark Bank API by its id
    #
    # ## Parameters (required):
    # - id [string]: object unique id. ex: '5656565656565656'
    #
    # ## Parameters (optional):
    # - user [Organization/Project object]: Organization or Project object. Not necessary if StarkBank.user was set before function call
    #
    # ## Return:
    # - FixedInvestment object with updated attributes
    def self.get(id, user: nil)
      StarkBank::Utils::Rest.get_id(id: id, user: user, **resource)
    end

    # # Retrieve FixedInvestments
    #
    # Receive a generator of FixedInvestment objects previously created in the Stark Bank API
    #
    # ## Parameters (optional):
    # - limit [integer, default nil]: maximum number of objects to be retrieved. Unlimited if nil. ex: 35
    # - after [Date, DateTime, Time or string, default nil]: date filter for objects created only after specified date. ex: Date.new(2020, 3, 10)
    # - before [Date, DateTime, Time or string, default nil]: date filter for objects created only before specified date. ex: Date.new(2020, 3, 10)
    # - status [list of strings, default nil]: filter for status of retrieved objects. ex: ['active', 'voided']
    # - sort [string, default '-created']: sort order considered in response. Valid options are 'created' or '-created'.
    # - user [Organization/Project object]: Organization or Project object. Not necessary if StarkBank.user was set before function call
    #
    # ## Return:
    # - generator of FixedInvestment objects with updated attributes
    def self.query(limit: nil, after: nil, before: nil, status: nil, sort: nil, user: nil)
      after = StarkCore::Utils::Checks.check_date(after)
      before = StarkCore::Utils::Checks.check_date(before)
      StarkBank::Utils::Rest.get_stream(
        limit: limit,
        after: after,
        before: before,
        status: status,
        sort: sort,
        user: user,
        **resource
      )
    end

    # # Retrieve paged FixedInvestments
    #
    # Receive a list of up to 100 FixedInvestment objects previously created in the Stark Bank API and the cursor to the next page.
    # Use this function instead of query if you want to manually page your requests.
    #
    # ## Parameters (optional):
    # - cursor [string, default nil]: cursor returned on the previous page function call
    # - limit [integer, default 100]: maximum number of objects to be retrieved. It must be an integer between 1 and 100. ex: 50
    # - after [Date, DateTime, Time or string, default nil]: date filter for objects created only after specified date. ex: Date.new(2020, 3, 10)
    # - before [Date, DateTime, Time or string, default nil]: date filter for objects created only before specified date. ex: Date.new(2020, 3, 10)
    # - status [list of strings, default nil]: filter for status of retrieved objects. ex: ['active', 'voided']
    # - sort [string, default '-created']: sort order considered in response. Valid options are 'created' or '-created'.
    # - user [Organization/Project object]: Organization or Project object. Not necessary if StarkBank.user was set before function call
    #
    # ## Return:
    # - list of FixedInvestment objects with updated attributes
    # - cursor to retrieve the next page of FixedInvestment objects
    def self.page(cursor: nil, limit: nil, after: nil, before: nil, status: nil, sort: nil, user: nil)
      after = StarkCore::Utils::Checks.check_date(after)
      before = StarkCore::Utils::Checks.check_date(before)
      return StarkBank::Utils::Rest.get_page(
        cursor: cursor,
        limit: limit,
        after: after,
        before: before,
        status: status,
        sort: sort,
        user: user,
        **resource
      )
    end

    # # Withdraw from FixedInvestments
    #
    # Withdraw from one or more FixedInvestments by setting the amount that remains in each of them.
    # The difference is withdrawn. The investment stays active while the withdrawal is processed,
    # and a full withdrawal makes it voided.
    #
    # ## Parameters (required):
    # - investments [list of hashes]: list of withdrawals, each with the investment :id and the :amount in cents that remains in it. Send 0 to withdraw everything. For a partial withdrawal, at least 100000 (= R$ 1,000.00) must remain. ex: [{ id: '5656565656565656', amount: 500000 }]
    #
    # ## Parameters (optional):
    # - user [Organization/Project object]: Organization or Project object. Not necessary if StarkBank.user was set before function call
    #
    # ## Return:
    # - list of FixedInvestment objects with updated attributes
    def self.patch(investments, user: nil)
      StarkBank::Utils::Rest.patch_multi(entities: investments, user: user, **resource)
    end

    # # Retrieve the FixedInvestment position
    #
    # Receive the consolidated position of your FixedInvestments between two dates
    #
    # ## Parameters (required):
    # - after [Date, DateTime, Time or string]: start date of the position. ex: Date.new(2026, 11, 26)
    # - before [Date, DateTime, Time or string]: end date of the position. ex: Date.new(2027, 11, 26)
    #
    # ## Parameters (optional):
    # - user [Organization/Project object]: Organization or Project object. Not necessary if StarkBank.user was set before function call
    #
    # ## Return:
    # - FixedInvestment::Position object with the consolidated amounts of the period
    def self.position(after:, before:, user: nil)
      json = StarkBank::Utils::Rest.get_raw(
        path: "#{StarkCore::Utils::API.endpoint(resource[:resource_name])}/position",
        query: {
          after: StarkCore::Utils::Checks.check_date(after),
          before: StarkCore::Utils::Checks.check_date(before)
        },
        raiseException: true,
        user: user
      ).json
      StarkCore::Utils::API.from_api_json(StarkBank::FixedInvestment::Position.resource[:sub_resource_maker], json['response'])
    end

    def self.resource
      {
        resource_name: 'FixedInvestment',
        resource_maker: proc { |json|
          FixedInvestment.new(
            id: json['id'],
            amount: json['amount'],
            nominal_amount: json['nominal_amount'],
            yield_amount: json['yield_amount'],
            tax: json['tax'],
            taxes: json['taxes'],
            start_date: json['start_date'],
            interest: json['interest'],
            interest_type: json['interest_type'],
            type: json['type'],
            status: json['status'],
            tags: json['tags'],
            transactions: json['transactions'],
            due: json['due'],
            created: json['created'],
            updated: json['updated']
          )
        }
      }
    end
  end
end

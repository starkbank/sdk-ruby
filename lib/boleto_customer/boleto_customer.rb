# frozen_string_literal: true

require('starkcore')
require_relative('../utils/rest')


module StarkBank
  # # BoletoCustomer object
  #
  # The payer of your boletos. A BoletoCustomer is created with the first boleto issued to a tax ID and updated
  # with the name and address of the next boletos issued to it.
  # Use its id to create a BoletoLink.
  #
  # ## Attributes (return-only):
  # - id [string]: unique id returned when the customer is created. ex: '5656565656565656'
  # - name [string]: customer full name. ex: 'Anthony Edward Stark'
  # - tax_id [string]: customer CPF or CNPJ. ex: '012.345.678-90'
  # - email [string]: customer email, if known. ex: 'tony@starkindustries.com'
  # - phone [string]: customer phone, if known. ex: '(11) 98300-0000'
  # - tags [list of strings]: list of strings for tagging
  # - address [hash]: customer address with the keys 'streetLine1', 'streetLine2', 'district', 'city', 'zipCode' and 'stateCode'
  # - charge_count [hash]: number of boletos of this customer. Keys: 'pending' and 'overdue'. ex: {'pending' => 2, 'overdue' => 1}
  class BoletoCustomer < StarkCore::Utils::Resource
    attr_reader :name, :tax_id, :email, :phone, :tags, :address, :charge_count, :id
    def initialize(id: nil, name: nil, tax_id: nil, email: nil, phone: nil, tags: nil, address: nil, charge_count: nil)
      super(id)
      @name = name
      @tax_id = tax_id
      @email = email
      @phone = phone
      @tags = tags
      @address = address
      @charge_count = charge_count
    end

    # # Retrieve a specific BoletoCustomer
    #
    # Receive a single BoletoCustomer object by passing its id
    #
    # ## Parameters (required):
    # - id [string]: object unique id. ex: '5656565656565656'
    #
    # ## Parameters (optional):
    # - user [Organization/Project object]: Organization or Project object. Not necessary if StarkBank.user was set before function call
    #
    # ## Return:
    # - BoletoCustomer object with updated attributes
    def self.get(id, user: nil)
      json = StarkBank::Utils::Rest.get_raw(
        path: "boleto/customer/#{id}",
        raiseException: true,
        user: user
      ).json
      return from_json(json['customer'])
    end

    # # Retrieve BoletoCustomers
    #
    # Receive a generator of BoletoCustomer objects. The status filter is not available.
    #
    # ## Parameters (optional):
    # - limit [integer, default nil]: maximum number of objects to be retrieved. Unlimited if nil. ex: 35
    # - tax_id [string, default nil]: filter for the customer CPF or CNPJ. ex: '012.345.678-90'
    # - tags [list of strings, default nil]: tags to filter retrieved objects. ex: ['tony', 'stark']
    # - user [Organization/Project object]: Organization or Project object. Not necessary if StarkBank.user was set before function call
    #
    # ## Return:
    # - generator of BoletoCustomer objects with updated attributes
    def self.query(limit: nil, tax_id: nil, tags: nil, user: nil)
      return to_enum(:query, limit: limit, tax_id: tax_id, tags: tags, user: user) unless block_given?

      cursor = nil
      loop do
        page_limit = limit.nil? ? 100 : [limit, 100].min
        customers, cursor = page(cursor: cursor, limit: page_limit, tax_id: tax_id, tags: tags, user: user)
        customers.each do |customer|
          return if limit == 0

          yield customer
          limit -= 1 unless limit.nil?
        end
        return if cursor.nil? || limit == 0
      end
    end

    # # Retrieve paged BoletoCustomers
    #
    # Receive a list of up to 100 BoletoCustomer objects and the cursor to the next page.
    # Use this function instead of query if you want to manually page your requests.
    #
    # ## Parameters (optional):
    # - cursor [string, default nil]: cursor returned on the previous page function call
    # - limit [integer, default nil]: maximum number of objects to be retrieved, from 1 to 100. ex: 35
    # - tax_id [string, default nil]: filter for the customer CPF or CNPJ. ex: '012.345.678-90'
    # - tags [list of strings, default nil]: tags to filter retrieved objects. ex: ['tony', 'stark']
    # - user [Organization/Project object]: Organization or Project object. Not necessary if StarkBank.user was set before function call
    #
    # ## Return:
    # - list of BoletoCustomer objects with updated attributes and cursor to retrieve the next page of BoletoCustomer objects
    def self.page(cursor: nil, limit: nil, tax_id: nil, tags: nil, user: nil)
      query = { cursor: cursor, limit: limit, tax_id: tax_id, tags: tags }
      json = StarkBank::Utils::Rest.get_raw(
        path: 'boleto/customer',
        query: query,
        raiseException: true,
        user: user
      ).json
      return json['customers'].map { |customer| from_json(customer) }, json['cursor']
    end

    def self.from_json(json)
      return StarkCore::Utils::API.from_api_json(resource[:resource_maker], json)
    end

    def self.resource
      {
        resource_name: 'BoletoCustomer',
        resource_maker: proc { |json|
          BoletoCustomer.new(
            id: json['id'],
            name: json['name'],
            tax_id: json['tax_id'],
            email: json['email'],
            phone: json['phone'],
            tags: json['tags'],
            address: json['address'],
            charge_count: json['charge_count']
          )
        }
      }
    end
  end
end

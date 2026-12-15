# frozen_string_literal: true

require('starkcore')
require_relative('../utils/rest')


module StarkBank
  # # BoletoLink object
  #
  # The BoletoLink is the payer page that shows every boleto of one BoletoCustomer.
  # Send it to the payer instead of the boleto PDF link. The link never expires and cannot be revoked,
  # so send it only to the payer. Creating a link again for the same customer returns the same id and url.
  # BoletoLink objects are created with the 'create' function.
  #
  # ## Attributes (return-only):
  # - id [string]: unique id of the link. ex: '0a1b2c3d4e5f60718293a4b5c6d7e8f9'
  # - url [string]: payer page url. ex: 'https://my-workspace.sandbox.starkbank.com/boletolink/0a1b2c3d4e5f60718293a4b5c6d7e8f9'
  class BoletoLink < StarkCore::Utils::Resource
    attr_reader :url, :id
    def initialize(id: nil, url: nil)
      super(id)
      @url = url
    end

    # # Create a BoletoLink
    #
    # Create the payer page of a BoletoCustomer, optionally sending it by email.
    # Each call with emails sends the link to each address again.
    #
    # ## Parameters (required):
    # - customer_id [string]: id of the BoletoCustomer. ex: '5656565656565656'
    #
    # ## Parameters (optional):
    # - emails [list of strings, default nil]: payer emails to receive the link. Any invalid address fails the whole call. ex: ['tony@starkindustries.com']
    # - user [Organization/Project object]: Organization or Project object. Not necessary if StarkBank.user was set before function call
    #
    # ## Return:
    # - BoletoLink object with updated attributes
    def self.create(customer_id, emails: nil, user: nil)
      payload = { customerId: customer_id }
      payload[:emails] = emails unless emails.nil?
      json = StarkBank::Utils::Rest.post_raw(
        path: 'boleto-link',
        payload: payload,
        raiseException: true,
        user: user
      ).json
      return StarkCore::Utils::API.from_api_json(resource[:resource_maker], json['sharedlink'])
    end

    def self.resource
      {
        resource_name: 'BoletoLink',
        resource_maker: proc { |json|
          BoletoLink.new(
            id: json['id'],
            url: json['url']
          )
        }
      }
    end
  end
end

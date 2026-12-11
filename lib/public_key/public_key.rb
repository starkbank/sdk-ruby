# frozen_string_literal: true

require('starkcore')
require_relative('../utils/rest')

module StarkBank
  # # PublicKey object
  #
  # The PublicKey object contains a public key used by Stark Bank to sign its responses, such as webhook messages.
  # Use it to verify that a message really came from Stark Bank. The most recent PublicKey is the one currently
  # in use by the API; older ones can be used to verify older messages.
  #
  # ## Attributes (return-only):
  # - content [string]: PEM-encoded public key content. ex: "-----BEGIN PUBLIC KEY-----\nMFYwEAYHKoZIzj0CAQYFK4EEAAoDQgAE...\n-----END PUBLIC KEY-----"
  # - created [DateTime]: creation datetime for the PublicKey. ex: DateTime.new(2020, 3, 10, 10, 30, 0, 0)
  class PublicKey < StarkCore::Utils::SubResource
    attr_reader :content, :created
    def initialize(content: nil, created: nil)
      @content = content
      @created = StarkCore::Utils::Checks.check_datetime(created)
    end

    # # Retrieve PublicKeys
    #
    # Receive an enumerator of PublicKey objects, ordered by creation date from newest to oldest
    #
    # ## Parameters (optional):
    # - limit [integer, default nil]: maximum number of objects to be retrieved. It must be an integer between 1 and 100. Unlimited if nil. ex: 1
    # - user [Organization/Project object, default nil]: Organization or Project object. Not necessary if StarkBank.user was set before function call
    #
    # ## Return:
    # - enumerator of PublicKey objects with updated attributes
    def self.query(limit: nil, user: nil)
      Enumerator.new do |enum|
        cursor = nil
        loop do
          public_keys, cursor = page(cursor: cursor, limit: limit, user: user)
          public_keys.each { |public_key| enum << public_key }
          break if limit || cursor.nil? || cursor.empty?
        end
      end
    end

    # # Retrieve paged PublicKeys
    #
    # Receive a list of up to 100 PublicKey objects, ordered by creation date from newest to oldest,
    # and the cursor to the next page. Use this function instead of query if you want to manually page your requests.
    #
    # ## Parameters (optional):
    # - cursor [string, default nil]: cursor returned on the previous page function call
    # - limit [integer, default nil]: maximum number of objects to be retrieved per page. It must be an integer between 1 and 100. The API returns up to 100 keys per page. ex: 50
    # - user [Organization/Project object, default nil]: Organization or Project object. Not necessary if StarkBank.user was set before function call
    #
    # ## Return:
    # - list of PublicKey objects with updated attributes
    # - cursor to retrieve the next page of PublicKey objects
    def self.page(cursor: nil, limit: nil, user: nil)
      # Rest.get_page can't be used: starkcore derives the list key from the resource name's last word ("keys"),
      # but this endpoint returns "publicKeys"
      json = StarkBank::Utils::Rest.get_raw(
        path: 'public-key',
        query: { cursor: cursor, limit: limit },
        user: user,
        raiseException: true
      ).json
      public_keys = json['publicKeys'].map do |public_key_json|
        StarkCore::Utils::API.from_api_json(resource[:resource_maker], public_key_json)
      end
      return public_keys, json['cursor']
    end

    def self.resource
      {
        resource_name: 'PublicKey',
        resource_maker: proc { |json|
          PublicKey.new(
            content: json['content'],
            created: json['created']
          )
        }
      }
    end
  end
end

# frozen_string_literal: true

require_relative('../utils/rest')

module StarkBank
  class CostCenter
    # # CostCenter::Eligible object
    #
    # The CostCenter::Eligible object identifies an entity allowed to approve the payment requests that activate a CostCenter::Rule.
    #
    # ## Parameters (required):
    # - id [string]: unique id of the entity allowed to approve. ex: '5656565656565656'
    # - type [string]: entity type. Options: 'member', 'project', 'organization', 'box' or 'system'
    #
    # ## Attributes (return-only):
    # - name [string]: entity name. ex: 'Tony Stark'
    # - email [string]: entity email. ex: 'tony@starkbank.com'
    # - picture_url [string]: entity profile picture URL
    # - status [string]: entity status. ex: 'active'
    class Eligible < StarkCore::Utils::SubResource
      attr_reader :id, :type, :name, :email, :picture_url, :status
      def initialize(id:, type:, name: nil, email: nil, picture_url: nil, status: nil)
        @id = id
        @type = type
        @name = name
        @email = email
        @picture_url = picture_url
        @status = status
      end

      def self.parse_eligibles(eligibles)
        resource_maker = StarkBank::CostCenter::Eligible.resource[:resource_maker]
        return eligibles if eligibles.nil?

        parsed_eligibles = []
        eligibles.each do |eligible|
          unless eligible.is_a? Eligible
            eligible = StarkCore::Utils::API.from_api_json(resource_maker, eligible)
          end
          parsed_eligibles << eligible
        end
        return parsed_eligibles
      end

      def self.resource
        {
          resource_name: 'Eligible',
          resource_maker: proc { |json|
            Eligible.new(
              id: json['id'],
              type: json['type'],
              name: json['name'],
              email: json['email'],
              picture_url: json['picture_url'],
              status: json['status']
            )
          }
        }
      end
    end
  end
end

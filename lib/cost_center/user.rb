# frozen_string_literal: true

require_relative('../utils/rest')

module StarkBank
  class CostCenter
    # # CostCenter::User object
    #
    # The CostCenter::User object grants a member, project or other entity access to a CostCenter.
    #
    # ## Parameters (required):
    # - id [string]: unique id of the entity receiving access. ex: '5656565656565656'
    # - type [string]: entity type. Options: 'member', 'project', 'organization', 'box' or 'system'
    # - permissions [list of strings]: permissions granted to the entity. Options: 'view' (see the cost center and its requests), 'request' (create payment requests) and 'schedule' (schedule approved requests in the Web Banking). ex: ['view', 'request']
    #
    # ## Attributes (return-only):
    # - name [string]: entity name. ex: 'Tony Stark'
    # - email [string]: entity email. ex: 'tony@starkbank.com'
    # - picture_url [string]: entity profile picture URL
    # - status [string]: entity status. ex: 'active'
    class User < StarkCore::Utils::SubResource
      attr_reader :id, :type, :permissions, :name, :email, :picture_url, :status
      def initialize(id:, type:, permissions:, name: nil, email: nil, picture_url: nil, status: nil)
        @id = id
        @type = type
        @permissions = permissions
        @name = name
        @email = email
        @picture_url = picture_url
        @status = status
      end

      def self.parse_users(users)
        resource_maker = StarkBank::CostCenter::User.resource[:resource_maker]
        return users if users.nil?

        parsed_users = []
        users.each do |user|
          unless user.is_a? User
            user = StarkCore::Utils::API.from_api_json(resource_maker, user)
          end
          parsed_users << user
        end
        return parsed_users
      end

      def self.resource
        {
          resource_name: 'User',
          resource_maker: proc { |json|
            User.new(
              id: json['id'],
              type: json['type'],
              permissions: json['permissions'],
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

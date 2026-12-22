# frozen_string_literal: true

require('starkcore')
require_relative('../utils/rest')


module StarkBank
  # # CostCenter object
  #
  # CostCenters group the PaymentRequests of your Workspace. Each cost center defines who can view and create
  # requests in it, the approval rules every request must satisfy before it is paid, and an optional policy
  # restricting which payment types and receivers are allowed.
  # Approving, denying and scheduling payment requests is done exclusively in the Web Banking, so every payment
  # goes through a manual check before it is sent.
  #
  # ## Parameters (required):
  # - name [string]: cost center name, unique in the Workspace. Must start with '#' and have only lowercase letters and numbers, with words separated by '-' or '_'. ex: '#marketing'
  # - users [list of CostCenter::User objects or hashes]: entities with access to the cost center and their permissions. ex: [StarkBank::CostCenter::User.new(id: '5656565656565656', type: 'member', permissions: ['view', 'request'])]
  # - rules [list of CostCenter::Rule objects or hashes]: approval rules. At least one rule must have amount_trigger: 1. ex: [StarkBank::CostCenter::Rule.new(name: 'Default', amount_trigger: 1, approvals_required: 1, eligibles: [StarkBank::CostCenter::Eligible.new(id: '5656565656565656', type: 'member')])]
  # - self_approval [bool]: whether the entity that created a payment request can also approve it. When false, make sure each rule has enough other eligibles. ex: false
  #
  # ## Parameters (optional):
  # - policy [CostCenter::Policy object or hash, default nil]: restrictions on the payment types and receivers allowed in the cost center. ex: StarkBank::CostCenter::Policy.new(payment_types: ['transfer'])
  #
  # ## Attributes (return-only):
  # - id [string]: unique id returned when the cost center is created. ex: '5656565656565656'
  # - email_boxes [list of hashes]: email boxes bound to the cost center. Only returned when 'emailBoxes' is passed in the expand parameter, and on create and update responses.
  # - badge_count [integer]: number of payment requests in the cost center awaiting an action from the user making the call. ex: 0
  # - created [DateTime]: creation datetime for the cost center. ex: DateTime.new(2020, 3, 10, 10, 30, 0, 0)
  # - updated [DateTime]: latest update datetime for the cost center. ex: DateTime.new(2020, 3, 10, 10, 30, 0, 0)
  class CostCenter < StarkCore::Utils::Resource
    attr_reader :name, :users, :rules, :self_approval, :policy, :id, :email_boxes, :badge_count, :created, :updated
    def initialize(
      name:, users:, rules:, self_approval:, policy: nil, id: nil, email_boxes: nil, badge_count: nil, created: nil,
      updated: nil
    )
      super(id)
      @name = name
      @users = User.parse_users(users)
      @rules = Rule.parse_rules(rules)
      @self_approval = self_approval
      @policy = Policy.parse_policy(policy)
      @email_boxes = email_boxes
      @badge_count = badge_count
      @created = StarkCore::Utils::Checks.check_datetime(created)
      @updated = StarkCore::Utils::Checks.check_datetime(updated)
    end

    # # Create CostCenter
    #
    # Send a single CostCenter for creation in the Stark Bank API
    #
    # ## Parameters (required):
    # - name [string]: cost center name, unique in the Workspace. Must start with '#' and have only lowercase letters and numbers, with words separated by '-' or '_'. ex: '#marketing'
    # - users [list of CostCenter::User objects or hashes]: entities with access to the cost center and their permissions. ex: [StarkBank::CostCenter::User.new(id: '5656565656565656', type: 'member', permissions: ['view', 'request'])]
    # - rules [list of CostCenter::Rule objects or hashes]: approval rules. At least one rule must have amount_trigger: 1. ex: [StarkBank::CostCenter::Rule.new(name: 'Default', amount_trigger: 1, approvals_required: 1, eligibles: [StarkBank::CostCenter::Eligible.new(id: '5656565656565656', type: 'member')])]
    # - self_approval [bool]: whether the entity that created a payment request can also approve it. ex: false
    #
    # ## Parameters (optional):
    # - policy [CostCenter::Policy object or hash, default nil]: restrictions on the payment types and receivers allowed in the cost center. ex: StarkBank::CostCenter::Policy.new(payment_types: ['transfer'])
    # - user [Organization/Project object, default nil]: Organization or Project object. Not necessary if StarkBank.user was set before function call
    #
    # ## Return:
    # - CostCenter object with updated attributes
    def self.create(name:, users:, rules:, self_approval:, policy: nil, user: nil)
      center = CostCenter.new(
        name: name,
        users: users,
        rules: rules,
        self_approval: self_approval,
        policy: policy
      )
      StarkBank::Utils::Rest.post_single(entity: center, user: user, **resource)
    end

    # # Retrieve a specific CostCenter
    #
    # Receive a single CostCenter object previously created in the Stark Bank API by its id
    #
    # ## Parameters (required):
    # - id [string]: object unique id. ex: '5656565656565656'
    #
    # ## Parameters (optional):
    # - expand [list of strings, default nil]: fields to expand information. Options: ['emailBoxes']
    # - user [Organization/Project object, default nil]: Organization or Project object. Not necessary if StarkBank.user was set before function call
    #
    # ## Return:
    # - CostCenter object with updated attributes
    def self.get(id, expand: nil, user: nil)
      StarkBank::Utils::Rest.get_id(id: id, expand: expand, user: user, **resource)
    end

    # # Retrieve CostCenters
    #
    # Receive a generator of CostCenter objects previously created in the Stark Bank API
    # When searching, matches may be spread across pages, so leave limit as nil to read every page.
    #
    # ## Parameters (optional):
    # - limit [integer, default nil]: maximum number of objects to be retrieved. Unlimited if nil. ex: 35
    # - ids [list of strings, default nil]: list of ids to filter retrieved objects. ex: ['5656565656565656', '4545454545454545']
    # - search [string, default nil]: search cost centers by name. ex: '#marketing'
    # - user [Organization/Project object, default nil]: Organization or Project object. Not necessary if StarkBank.user was set before function call
    #
    # ## Return:
    # - generator of CostCenter objects with updated attributes
    def self.query(limit: nil, ids: nil, search: nil, user: nil)
      StarkBank::Utils::Rest.get_stream(limit: limit, ids: ids, search: search, user: user, **resource)
    end

    # # Retrieve paged CostCenters
    #
    # Receive a list of up to 100 CostCenter objects previously created in the Stark Bank API and the cursor to the next page.
    # Use this function instead of query if you want to manually page your requests.
    # When searching, matches may be spread across pages, so keep following the cursor until it is nil.
    #
    # ## Parameters (optional):
    # - cursor [string, default nil]: cursor returned on the previous page function call
    # - limit [integer, default 100]: maximum number of objects to be retrieved. It must be an integer between 1 and 100. ex: 50
    # - ids [list of strings, default nil]: list of ids to filter retrieved objects. ex: ['5656565656565656', '4545454545454545']
    # - search [string, default nil]: search cost centers by name. ex: '#marketing'
    # - user [Organization/Project object, default nil]: Organization or Project object. Not necessary if StarkBank.user was set before function call
    #
    # ## Return:
    # - list of CostCenter objects with updated attributes
    # - cursor to retrieve the next page of CostCenter objects
    def self.page(cursor: nil, limit: nil, ids: nil, search: nil, user: nil)
      return StarkBank::Utils::Rest.get_page(
        cursor: cursor,
        limit: limit,
        ids: ids,
        search: search,
        user: user,
        **resource
      )
    end

    # # Update CostCenter entity
    #
    # Update a CostCenter by passing its id. At least one parameter must be informed, and the ones left out are kept unchanged.
    # users and rules replace the whole list, so send every user or rule the cost center must keep.
    # A partial policy clears the restrictions it leaves out. To remove all restrictions, send a policy with every list empty.
    #
    # ## Parameters (required):
    # - id [string]: CostCenter id. ex: '5656565656565656'
    #
    # ## Parameters (optional):
    # - name [string, default nil]: new cost center name, following the same format as on creation. ex: '#marketing-latam'
    # - users [list of CostCenter::User objects or hashes, default nil]: new list of entities with access to the cost center.
    # - rules [list of CostCenter::Rule objects or hashes, default nil]: new list of approval rules, following the same constraints as on creation.
    # - self_approval [bool, default nil]: whether the entity that created a payment request can also approve it. ex: true
    # - policy [CostCenter::Policy object or hash, default nil]: new policy. ex: StarkBank::CostCenter::Policy.new(payment_types: ['transfer', 'boleto-payment'])
    # - user [Organization/Project object, default nil]: Organization or Project object. Not necessary if StarkBank.user was set before function call
    #
    # ## Return:
    # - target CostCenter with updated attributes
    def self.update(id, name: nil, users: nil, rules: nil, self_approval: nil, policy: nil, user: nil)
      payload = {
        name: name,
        users: users,
        rules: rules,
        self_approval: self_approval,
        policy: policy
      }
      StarkBank::Utils::Rest.patch_id(id: id, user: user, **payload, **resource)
    end

    # # Delete a CostCenter entity
    #
    # Delete a CostCenter previously created in the Stark Bank API. This action cannot be undone.
    # Payment requests still pending in the cost center are not canceled, so resolve them before deleting it.
    #
    # ## Parameters (required):
    # - id [string]: CostCenter unique id. ex: '5656565656565656'
    #
    # ## Parameters (optional):
    # - user [Organization/Project object, default nil]: Organization or Project object. Not necessary if StarkBank.user was set before function call
    #
    # ## Return:
    # - deleted CostCenter object
    def self.delete(id, user: nil)
      StarkBank::Utils::Rest.delete_id(id: id, user: user, **resource)
    end

    def self.resource
      {
        resource_name: 'CostCenter',
        resource_maker: proc { |json|
          CostCenter.new(
            id: json['id'],
            name: json['name'],
            users: json['users'],
            rules: json['rules'],
            self_approval: json['self_approval'],
            policy: json['policy'],
            email_boxes: json['email_boxes'],
            badge_count: json['badge_count'],
            created: json['created'],
            updated: json['updated']
          )
        }
      }
    end
  end
end

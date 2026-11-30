# frozen_string_literal: true

require_relative('../utils/rest')

module StarkBank
  class CostCenter
    # # CostCenter::Rule object
    #
    # The CostCenter::Rule object defines the approvals a payment request needs before it is paid.
    # A rule is activated when the request amount is greater than or equal to its amount_trigger, and every
    # activated rule must collect approvals_required approvals from its eligibles.
    # At least one rule of the CostCenter must have amount_trigger: 1, two rules cannot have the same set of
    # eligibles, and approvals_required cannot be greater than the number of eligibles.
    #
    # ## Parameters (required):
    # - name [string]: rule name. ex: 'Default'
    # - amount_trigger [integer]: minimum request amount, in cents, that activates the rule. Must be at least 1. ex: 1 (= R$ 0.01)
    # - approvals_required [integer]: number of approvals the request needs from the eligibles. ex: 1
    # - eligibles [list of CostCenter::Eligible objects or hashes]: entities allowed to approve. ex: [StarkBank::CostCenter::Eligible.new(id: '5656565656565656', type: 'member')]
    class Rule < StarkCore::Utils::SubResource
      attr_reader :name, :amount_trigger, :approvals_required, :eligibles
      def initialize(name:, amount_trigger:, approvals_required:, eligibles:)
        @name = name
        @amount_trigger = amount_trigger
        @approvals_required = approvals_required
        @eligibles = Eligible.parse_eligibles(eligibles)
      end

      def self.parse_rules(rules)
        resource_maker = StarkBank::CostCenter::Rule.resource[:resource_maker]
        return rules if rules.nil?

        parsed_rules = []
        rules.each do |rule|
          unless rule.is_a? Rule
            rule = StarkCore::Utils::API.from_api_json(resource_maker, rule)
          end
          parsed_rules << rule
        end
        return parsed_rules
      end

      def self.resource
        {
          resource_name: 'Rule',
          resource_maker: proc { |json|
            Rule.new(
              name: json['name'],
              amount_trigger: json['amount_trigger'],
              approvals_required: json['approvals_required'],
              eligibles: json['eligibles']
            )
          }
        }
      end
    end
  end
end

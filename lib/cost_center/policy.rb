# frozen_string_literal: true

require_relative('../utils/rest')

module StarkBank
  class CostCenter
    # # CostCenter::Policy object
    #
    # The CostCenter::Policy object restricts the payments that can be requested in a CostCenter.
    # An empty or missing list means no restriction on that dimension.
    # allowed_tax_ids, allowed_pix_keys and allowed_accounts are evaluated together: a payment passes if it matches
    # at least one of the restrictions it can be compared to. A payment that carries none of the restricted data,
    # such as a utility payment, is not blocked by them, so use payment_types to block those.
    # The policy is checked when the request is created and again right before the payment is sent.
    #
    # ## Parameters (optional):
    # - payment_types [list of strings, default nil]: allowed payment types. Options: 'transfer', 'boleto-payment', 'utility-payment', 'tax-payment', 'darf-payment', 'brcode-payment', 'starkcode-payment', 'transaction', 'str-bacen-payment', 'str-internal-request', 'str-external-request', 'str-institution-request' or 'str-institution-reversal'. ex: ['transfer', 'brcode-payment']
    # - allowed_tax_ids [list of strings, default nil]: up to 100 receiver CPFs or CNPJs, with or without punctuation. ex: ['20.018.183/0001-80']
    # - allowed_pix_keys [list of strings, default nil]: up to 100 receiver Pix keys. ex: ['tony@starkbank.com']
    # - allowed_accounts [list of hashes, default nil]: up to 100 receiver accounts, each with 'bank_code', 'branch_code', 'account_number' and 'tax_id' (snake_case keys, as the SDK converts them to the API format), all mandatory. ex: [{ 'bank_code' => '20018183', 'branch_code' => '0001', 'account_number' => '6341320293413440', 'tax_id' => '20.018.183/0001-80' }]
    class Policy < StarkCore::Utils::SubResource
      attr_reader :payment_types, :allowed_tax_ids, :allowed_pix_keys, :allowed_accounts
      def initialize(payment_types: nil, allowed_tax_ids: nil, allowed_pix_keys: nil, allowed_accounts: nil)
        @payment_types = payment_types
        @allowed_tax_ids = allowed_tax_ids
        @allowed_pix_keys = allowed_pix_keys
        @allowed_accounts = allowed_accounts
      end

      def self.parse_policy(policy)
        resource_maker = StarkBank::CostCenter::Policy.resource[:resource_maker]
        return policy if policy.nil?
        return policy if policy.is_a? Policy

        return StarkCore::Utils::API.from_api_json(resource_maker, policy)
      end

      def self.resource
        {
          resource_name: 'Policy',
          resource_maker: proc { |json|
            Policy.new(
              payment_types: json['payment_types'],
              allowed_tax_ids: json['allowed_tax_ids'],
              allowed_pix_keys: json['allowed_pix_keys'],
              allowed_accounts: json['allowed_accounts']
            )
          }
        }
      end
    end
  end
end

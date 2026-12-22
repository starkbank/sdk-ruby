# frozen_string_literal: true

require_relative('./test_helper.rb')
require('securerandom')

class ExampleGenerator
  def self.invoice_example
    StarkBank::Invoice.new(
      amount: 100_000,
      due: Time.now + 5 * 24 * 3600,
      name: 'Random Company',
      tax_id: '012.345.678-90',
      expiration: 3600 * 2,
      fine: 0.00,
      interest: 0.00,
      descriptions: [
        {
          key: 'product A',
          value: 'R$ 123,00'
        },
        {
          key: 'product B',
          value: 'R$ 223,00'
        },
        {
          key: 'taxes',
          value: 'R$ 122,00'
        }
      ],
      discounts: [
        {
          percentage: 5,
          due: Time.now + 24 * 3600
        },
        {
          percentage: 2.5,
          due: Time.now + 2 * 24 * 3600
        }
      ]
    )
  end

  def self.boleto_example
    StarkBank::Boleto.new(
      amount: 100_000,
      due: Time.now + 5 * 24 * 3600,
      name: 'Random Company',
      street_line_1: 'Rua ABC',
      street_line_2: 'Ap 123',
      district: 'Jardim Paulista',
      city: 'São Paulo',
      state_code: 'SP',
      zip_code: '01234-567',
      tax_id: '012.345.678-90',
      overdue_limit: 10,
      receiver_name: 'Random Receiver',
      receiver_tax_id: '123.456.789-09',
      fine: 0.00,
      interest: 0.00,
      descriptions: [
        {
          text: 'product A',
          amount: 123
        },
        {
          text: 'product B',
          amount: 456
        },
        {
          text: 'product C',
          amount: 789
        }
      ],
      discounts: [
        {
          percentage: 5,
          date: (Time.now + 24 * 3600).to_date
        },
        {
          percentage: 2.5,
          date: (Time.now + 2 * 24 * 3600).to_date
        }
      ]
    )
  end

  def self.cost_center_example
    StarkBank::CostCenter.new(
      name: "#sdk-test-#{SecureRandom.hex(6)}",
      self_approval: false,
      users: [
        StarkBank::CostCenter::User.new(id: StarkBank.user.id, type: 'project', permissions: %w[view request])
      ],
      rules: [
        StarkBank::CostCenter::Rule.new(
          name: 'Default',
          amount_trigger: 1,
          approvals_required: 1,
          eligibles: [StarkBank::CostCenter::Eligible.new(id: StarkBank.user.id, type: 'project')]
        )
      ],
      policy: StarkBank::CostCenter::Policy.new(
        payment_types: %w[transfer brcode-payment],
        allowed_tax_ids: ['20018183000180']
      )
    )
  end

  def self.webhook_example
    StarkBank::Webhook.new(
      url: "https://webhook.site/#{SecureRandom.uuid}",
      subscriptions: %w[transfer boleto boleto-payment utility-payment boleto-holmes]
    )
  end

  def self.workspace_example
    uuid = SecureRandom.uuid
    StarkBank::Workspace.new(
      username: "starkv2-#{uuid}",
      name: "Stark V2: #{uuid}",
      allowed_tax_ids: ['20.018.183/0001-80']
    )
  end

  def self.boleto_payment_example(schedule: true)
    StarkBank::BoletoPayment.new(
      line: '34191.09008 61713.957308 71444.640008 2 934300' + rand(1e8 - 1).to_s.rjust(8, '0'),
      scheduled: schedule ? Date.today + 2 : nil,
      description: 'Boleto payment description',
      tax_id: '20.018.183/0001-80'
    )
  end

  def self.brcode_payment_example(invoice: nil, schedule: true)
    if invoice.nil?
      invoice = StarkBank::Invoice.create([invoice_example])[0]
    end
    StarkBank::BrcodePayment.new(
      brcode: invoice.brcode,
      scheduled: schedule ? DateTime.now + 600 : nil,
      description: 'paying a Pix',
      tax_id: '20.018.183/0001-80',
      rules: [
        StarkBank::BrcodePayment::Rule.new(
          key: 'resendingLimit',
          value: 5
        )
      ]
    )
  end

  def self.transaction_example
    StarkBank::Transaction.new(
      amount: 50,
      receiver_id: '5768064935133184',
      external_id: SecureRandom.base64,
      description: 'Transfer description'
    )
  end

  def self.transfer_example(schedule: false)
    StarkBank::Transfer.new(
      amount: rand(1000),
      name: 'Anthony Edward Stark',
      tax_id: '01234567890',
      bank_code: '01',
      branch_code: '0001',
      account_number: '10000-0',
      display_description: 'Transfer to Anthony Edward Stark',
      account_type: 'checking',
      external_id: 'ruby-' + rand(1e10).to_s,
      scheduled: schedule ? Time.now + 24 * 3600 : nil,
      rules: [
        StarkBank::Transfer::Rule.new(
          key: 'resendingLimit',
          value: 5
        )
      ]
    )
  end

  def self.verified_account_bank_info_example
    StarkBank::VerifiedAccount.new(
      tax_id: '911.544.440-66',
      number: '76543-8',
      bank_code: '341',
      branch_code: '2201',
      type: 'checking',
      name: 'Daenerys Targaryen Stormborn',
      tags: ['verified-account-test']
    )
  end

  def self.verified_account_pix_key_example
    StarkBank::VerifiedAccount.new(
      tax_id: '039.946.040-36',
      key_id: 'arya.stark@starkbank.com',
      tags: ['verified-account-test']
    )
  end

  def self.verified_transfer_example(account_id)
    StarkBank::VerifiedTransfer.new(
      amount: 1000,
      account_id: account_id,
      tags: ['verified-transfer-test'],
      description: 'Test description',
      display_description: 'Test displayDescription',
      rules: [
        StarkBank::Transfer::Rule.new(
          key: 'resendingLimit',
          value: 5
        )
      ]
    )
  end

  def self.utility_payment_example(schedule: true)
    StarkBank::UtilityPayment.new(
      bar_code: '8366000' + rand(1e5).to_s.rjust(8, '0') + '01380074119002551100010601813',
      scheduled: schedule ? Date.today + 2 : nil,
      description: 'Utility payment description',
    )
  end

  def self.darf_payment_example(schedule: true)
    StarkBank::DarfPayment.new(
      revenue_code: "1240",
      tax_id: "012.345.678-90",
      competence: Date.today - 2,
      reference_number: "2340978970",
      nominal_amount: 1234,
      fine_amount: 12,
      interest_amount: 34,
      due: Date.today + 10,
      scheduled: schedule ? Date.today + 2 : nil,
      tags: ["test1", "test2"],
      description: "Darf payment description"
    )
  end

  def self.tax_payment_example(schedule: true)
    StarkBank::TaxPayment.new(
      bar_code: '8566000' + rand(1e5).to_s.rjust(8, '0') + '00640074119002551100010601813',
      scheduled: schedule ? Date.today + 2 : nil,
      description: 'Tax payment description',
      tags: ['test1', 'test2', 'test3']
    )
  end

  def self.payment_request_example
    payment = create_payment
    due = nil
    unless payment.is_a?(StarkBank::Transaction)
      days = rand(1..10)
      due = Date.today + days
    end
    StarkBank::PaymentRequest.new(payment: payment, center_id: ENV['SANDBOX_CENTER_ID'], due: due)
  end

  def self.create_payment
    option = rand(5)
    case option
    when 0
      transfer_example(schedule: false)
    when 1
      transaction_example
    when 2
      boleto_payment_example(schedule: false)
    when 3
      utility_payment_example(schedule: false)
    when 4
      brcode_payment_example(schedule: false)
    else
      raise(ArgumentError, 'Bad random number')
    end
  end

  def self.dynamic_brcode_example
    StarkBank::DynamicBrcode.new(
      amount: 100_000,
      expiration: 3600 * 2,
      tags: ["test1", "test2"],
      rules: [
        StarkBank::DynamicBrcode::Rule.new(
          key: 'allowedTaxIds',
          value: ["012.345.678-90"]
        )
      ]
    )
  end

  def self.corporatecard_example
    holder = StarkBank::CorporateHolder.create(holders: [self.corporateholder_example])[0]

    StarkBank::CorporateCard.new(
      holder_id: holder.id
    )
  end

  def self.corporateholder_example
    StarkBank::CorporateHolder.new(
      name: 'Test Ruby SDK - ' + rand(1e10).to_s,
      permissions: [
        StarkBank::CorporateHolder::Permission.new(
          owner_id: ENV['SANDBOX_ID'],
          owner_type: "project"
        )
      ]
    )
  end

  def self.corporateinvoice_example
    StarkBank::CorporateInvoice.new(
      amount: 10000
    )
  end

  def self.corporatewithdrawal_example
    StarkBank::CorporateWithdrawal.new(
      amount: 10000,
      external_id: SecureRandom.base64
    )
  end

  def self.merchant_session_example
    StarkBank::MerchantSession.new(
      allowed_funding_types: ['credit', 'debit'],
      allowed_installments: [
        StarkBank::MerchantSession::AllowedInstallment.new(total_amount: 5000, count: 1),
        StarkBank::MerchantSession::AllowedInstallment.new(total_amount: 5500, count: 2)
      ],
      expiration: 3600
    )
  end

  def self.merchant_session_purchase_example
    StarkBank::MerchantSession::Purchase.new(
      amount: 100,
      card_expiration: '2035-01',
      card_number: '5579718869788870',
      card_security_code: '123',
      holder_name: 'Tony Stark',
      funding_type: 'credit'
    )
  end

  def self.merchant_purchase_example(card_id)
    StarkBank::MerchantPurchase.new(
      amount: 10_000,
      card_id: card_id,
      funding_type: 'credit',
      installment_count: 5,
      billing_city: 'Sao Paulo',
      billing_country_code: 'BRA',
      billing_state_code: 'SP',
      billing_street_line_1: 'Rua do Holder Name, 123',
      billing_street_line_2: '1 andar',
      billing_zip_code: '11111-111',
      holder_email: 'holdeName@email.com',
      holder_phone: '11111111111',
      holder_id: '565656555656',
      soft_descriptor: 'Soft Descriptor',
      metadata: {
        userAgent: 'userAgent',
        userIp: '255.255.255.255',
        language: 'pt-BR',
        timezoneOffset: 3,
        extraData: 'extraData'
      },
      tags: ['teste']
    )
  end

  def self.split_receiver_example
    StarkBank::SplitReceiver.new(
      name: 'Jamie Lannister - ' + rand(1e10).to_s,
      tax_id: '594.739.480-42',
      bank_code: '20018183',
      branch_code: '0001',
      account_number: rand(1e8).to_i.to_s + '-0',
      account_type: 'checking',
      tags: ['test']
    )
  end

  def self.split_profile_example
    {
      interval: 'day',
      delay: 0
    }
  end

  def self.invoice_pull_subscription_example
    StarkBank::InvoicePullSubscription.new(
      start: Date.today + 1,
      interval: 'month',
      pull_mode: 'automatic',
      pull_retry_limit: 3,
      type: 'push',
      amount: 100,
      name: 'Iron Bank S.A.',
      tax_id: '012.345.678-90',
      end: Date.today + 30,
      data: {
        'accountNumber' => '9123900000',
        'bankCode' => '05097757',
        'branchCode' => '1126',
        'taxId' => '20.018.183/0001-80'
      },
      tags: ['test1', 'test2']
    )
  end

  def self.invoice_pull_request_example(subscription_id:, invoice_id:)
    StarkBank::InvoicePullRequest.new(
      subscription_id: subscription_id,
      invoice_id: invoice_id,
      due: Time.now + 24 * 3600,
      tags: ['test1', 'test2']
    )
  end

  def self.organization_example
    StarkBank::Organization.new(
      environment: 'sandbox',
      id: ENV['SANDBOX_ORGANIZATION_ID'], # '9999999999999999',
      private_key: ENV['SANDBOX_ORGANIZATION_PRIVATE_KEY'] # '-----BEGIN EC PRIVATE KEY-----\nMHQCAQEEIBEcEJZLk/DyuXVsEjz0w4vrE7plPXhQxODvcG1Jc0WToAcGBSuBBAAK\noUQDQgAE6t4OGx1XYktOzH/7HV6FBukxq0Xs2As6oeN6re1Ttso2fwrh5BJXDq75\nmSYHeclthCRgU8zl6H1lFQ4BKZ5RCQ==\n-----END EC PRIVATE KEY-----'
    )
  end

  def self.api_client_example
    StarkBank::ApiClient.new(
      environment: 'sandbox',
      id: ENV['SANDBOX_API_CLIENT_ID'], # '5656565656565656',
      private_key: ENV['SANDBOX_API_CLIENT_PRIVATE_KEY']
    )
  end
end

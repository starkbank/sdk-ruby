# frozen_string_literal: true

require_relative('../test_helper.rb')
require_relative('../example_generator.rb')

describe(StarkBank::CostCenter, '#cost_center#') do
  before do
    @created_ids = []
  end

  after do
    @created_ids.each do |id|
      begin
        StarkBank::CostCenter.delete(id)
      rescue StandardError
        # sandbox timeouts are frequent; leftovers are swept separately
        next
      end
    end
  end

  def create_example(example = ExampleGenerator.cost_center_example)
    center = StarkBank::CostCenter.create(
      name: example.name,
      users: example.users,
      rules: example.rules,
      self_approval: example.self_approval,
      policy: example.policy
    )
    @created_ids << center.id
    center
  end

  def error_codes
    yield
    flunk('expected StarkBank::Error::InputErrors')
  rescue StarkBank::Error::InputErrors => e
    e.errors.map(&:code)
  end

  it 'create, get and delete' do
    center = create_example
    expect(center.id).wont_be_nil
    expect(center.policy.allowed_tax_ids).must_equal(['20.018.183/0001-80'])
    expect(center.rules[0].eligibles[0].id).must_equal(StarkBank.user.id)

    fetched = StarkBank::CostCenter.get(center.id, expand: ['emailBoxes'])
    expect(fetched.id).must_equal(center.id)
    expect(fetched.name).must_equal(center.name)
    expect(fetched.users[0]).must_be_instance_of(StarkBank::CostCenter::User)

    deleted = StarkBank::CostCenter.delete(center.id)
    expect(deleted.id).must_equal(center.id)

    expect(error_codes { StarkBank::CostCenter.get(center.id) }).must_include('invalidCostCenter')
  end

  it 'create with hashes' do
    example = ExampleGenerator.cost_center_example
    center = StarkBank::CostCenter.create(
      name: example.name,
      self_approval: true,
      users: [{ 'id' => StarkBank.user.id, 'type' => 'project', 'permissions' => ['view'] }],
      rules: [{
        'name' => 'Default',
        'amountTrigger' => 1,
        'approvalsRequired' => 1,
        'eligibles' => [{ 'id' => StarkBank.user.id, 'type' => 'project' }]
      }]
    )
    @created_ids << center.id
    expect(center.policy).must_be_nil
    expect(center.self_approval).must_equal(true)
  end

  it 'create with allowed accounts and pix keys' do
    example = ExampleGenerator.cost_center_example
    account = {
      'bank_code' => '20018183',
      'branch_code' => '0001',
      'account_number' => '6341320293413440',
      'tax_id' => '20.018.183/0001-80'
    }
    returned = {
      'bankCode' => '20018183',
      'branchCode' => '0001',
      'accountNumber' => '6341320293413440',
      'taxId' => '20.018.183/0001-80'
    }
    center = StarkBank::CostCenter.create(
      name: example.name,
      users: example.users,
      rules: example.rules,
      self_approval: example.self_approval,
      policy: StarkBank::CostCenter::Policy.new(
        allowed_accounts: [account],
        allowed_pix_keys: ['tony@starkbank.com']
      )
    )
    @created_ids << center.id
    expect(center.policy.allowed_accounts).must_equal([returned])
    expect(center.policy.allowed_pix_keys).must_equal(['tony@starkbank.com'])
  end

  it 'update' do
    center = create_example
    name = "#{center.name}-updated"

    updated = StarkBank::CostCenter.update(
      center.id,
      name: name,
      policy: StarkBank::CostCenter::Policy.new(payment_types: ['transfer', 'boleto-payment'])
    )
    expect(updated.name).must_equal(name)
    expect(updated.policy.payment_types).must_equal(['transfer', 'boleto-payment'])
    expect(updated.policy.allowed_tax_ids).must_equal([])
    expect(updated.rules.length).must_equal(1)

    updated = StarkBank::CostCenter.update(
      center.id,
      policy: StarkBank::CostCenter::Policy.new(
        payment_types: [],
        allowed_tax_ids: [],
        allowed_pix_keys: [],
        allowed_accounts: []
      )
    )
    expect(updated.policy.payment_types).must_equal([])

    example = ExampleGenerator.cost_center_example
    updated = StarkBank::CostCenter.update(center.id, users: example.users, rules: example.rules)
    expect(updated.users[0].id).must_equal(StarkBank.user.id)
  end

  it 'empty update' do
    center = create_example
    expect(error_codes { StarkBank::CostCenter.update(center.id) }).must_include('invalidJson')
  end

  it 'invalid name' do
    example = ExampleGenerator.cost_center_example
    codes = error_codes do
      StarkBank::CostCenter.create(
        name: 'Invalid Name',
        users: example.users,
        rules: example.rules,
        self_approval: example.self_approval
      )
    end
    expect(codes).must_include('invalidName')
  end

  it 'duplicate name' do
    center = create_example
    example = ExampleGenerator.cost_center_example
    codes = error_codes do
      StarkBank::CostCenter.create(
        name: center.name,
        users: example.users,
        rules: example.rules,
        self_approval: example.self_approval
      )
    end
    expect(codes).must_include('invalidCostCenter')
  end

  it 'query by ids and limit' do
    center = create_example
    centers = StarkBank::CostCenter.query(ids: [center.id]).to_a
    expect(centers.map(&:id)).must_equal([center.id])

    centers = StarkBank::CostCenter.query(limit: 5).to_a
    expect(centers.length).must_be :>, 0
    expect(centers.length).must_be :<=, 5
  end

  it 'query with search' do
    center = create_example
    centers = StarkBank::CostCenter.query(search: center.name).to_a
    expect(centers.map(&:id)).must_include(center.id)
  end

  it 'page' do
    3.times { create_example }

    centers, cursor = StarkBank::CostCenter.page(limit: 2)
    expect(centers.length).must_equal(2)
    expect(cursor).wont_be_nil

    ids = centers.map(&:id)
    centers, = StarkBank::CostCenter.page(limit: 2, cursor: cursor)
    centers.each do |center|
      expect(ids).wont_include(center.id)
      ids << center.id
    end
    expect(ids.length).must_be :>=, 3
  end
end

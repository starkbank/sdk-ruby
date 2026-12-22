# frozen_string_literal: true

require_relative('../test_helper.rb')
require('minitest/mock')

describe(StarkBank::ApiClient, '#api-client#') do
  before do
    @private_key, = StarkBank::Key.create
  end

  def build(workspace_id: nil)
    StarkBank::ApiClient.new(
      environment: 'sandbox',
      id: '5656565656565656',
      private_key: @private_key,
      workspace_id: workspace_id
    )
  end

  def capture_request(code: '200', body: nil)
    body ||= {
      balances: [{ id: '5656565656565656', amount: 200, currency: 'BRL', updated: '2026-12-01T10:30:00+00:00' }]
    }
    http = Struct.new(:req) { def request(req); self.req = req; end }.new
    response = Struct.new(:code, :body).new(code, body.to_json)
    Net::HTTP.stub(:start, response, http) { yield }
    http.req
  end

  def signed_by?(req, user)
    EllipticCurve::Ecdsa.verify(
      "#{req['Access-Id']}:#{req['Access-Time']}:",
      EllipticCurve::Signature.fromBase64(req['Access-Signature']),
      user.private_key.publicKey
    )
  end

  it 'sends the access id without workspace_id' do
    req = capture_request { StarkBank::Balance.get(user: build) }
    expect(req['Access-Id']).must_equal('api-client/5656565656565656')
  end

  it 'sends the access id with workspace_id' do
    req = capture_request { StarkBank::Balance.get(user: build(workspace_id: '4848484848484848')) }
    expect(req['Access-Id']).must_equal('api-client/5656565656565656/workspace/4848484848484848')
  end

  it 'replaces workspace_id without changing the original' do
    api_client = build(workspace_id: '4848484848484848')
    replaced = StarkBank::ApiClient.replace(api_client, '1212121212121212')
    expect(replaced).must_be_instance_of(StarkBank::ApiClient)
    expect(replaced.workspace_id).must_equal('1212121212121212')
    expect(replaced.id).must_equal(api_client.id)
    expect(replaced.environment).must_equal(api_client.environment)
    expect(replaced.pem).must_equal(api_client.pem)
    expect(api_client.workspace_id).must_equal('4848484848484848')
  end

  it 'signs the request when passed as user' do
    api_client = build
    balance = nil
    req = capture_request { balance = StarkBank::Balance.get(user: api_client) }
    expect(StarkBank.user).must_be_instance_of(StarkBank::Project)
    expect(req['Access-Id']).must_equal('api-client/5656565656565656')
    expect(signed_by?(req, api_client)).must_equal(true)
    expect(balance).must_be_instance_of(StarkBank::Balance)
    expect(balance.amount).must_equal(200)
  end

  it 'signs the request when set as default user' do
    default_user = StarkBank.user
    api_client = build
    begin
      StarkBank.user = api_client
      req = capture_request { StarkBank::Balance.get }
    ensure
      StarkBank.user = default_user
    end
    expect(req['Access-Id']).must_equal('api-client/5656565656565656')
    expect(signed_by?(req, api_client)).must_equal(true)
  end

  it 'raises the input errors returned by the API' do
    body = { errors: [{ code: 'invalidCredentials', message: 'Invalid credentials' }] }
    error = nil
    req = capture_request(code: '400', body: body) do
      error = expect { StarkBank::Balance.get(user: build(workspace_id: '4848484848484848')) }.must_raise(StarkCore::Error::InputErrors)
    end
    expect(req['Access-Id']).must_equal('api-client/5656565656565656/workspace/4848484848484848')
    expect(error.errors.map(&:code)).must_equal(['invalidCredentials'])
    expect(error.errors.first.message).must_include('Invalid credentials')
  end

  it 'keeps the access id of projects and organizations' do
    params = { environment: 'sandbox', id: '5656565656565656', private_key: @private_key }
    organization = StarkBank::Organization.new(**params)
    {
      StarkBank::Project.new(**params) => 'project/5656565656565656',
      organization => 'organization/5656565656565656',
      StarkBank::Organization.replace(organization, '4848484848484848') => 'organization/5656565656565656/workspace/4848484848484848'
    }.each do |user, access_id|
      req = capture_request { StarkBank::Balance.get(user: user) }
      expect(req['Access-Id']).must_equal(access_id)
    end
  end
end

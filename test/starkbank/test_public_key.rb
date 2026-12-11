# frozen_string_literal: true

require_relative('../test_helper.rb')

describe(StarkBank::PublicKey, '#public-key#') do
  it 'query' do
    public_keys = StarkBank::PublicKey.query.to_a
    expect(public_keys.length).must_be(:>=, 1)

    public_keys.each do |public_key|
      assert public_key.is_a?(StarkBank::PublicKey)
      assert public_key.content.include?('BEGIN PUBLIC KEY')
      assert public_key.created.is_a?(DateTime)
    end

    created_list = public_keys.map(&:created)
    expect(created_list).must_equal(created_list.sort.reverse)
  end

  it 'query with limit' do
    public_keys = StarkBank::PublicKey.query(limit: 1).to_a
    expect(public_keys.length).must_equal(1)

    newest = StarkBank::PublicKey.query.first
    expect(public_keys[0].content).must_equal(newest.content)
  end

  it 'query with invalid limit' do
    error = expect { StarkBank::PublicKey.query(limit: 150).to_a }.must_raise(StarkBank::Error::InputErrors)
    expect(error.errors.length).must_equal(1)
    expect(error.errors[0].code).must_equal('invalidLimit')
  end

  it 'page' do
    cursor = nil
    contents = []
    2.times do
      public_keys, cursor = StarkBank::PublicKey.page(limit: 1, cursor: cursor)
      expect(public_keys.length).must_be(:<=, 1)
      public_keys.each do |public_key|
        assert !contents.include?(public_key.content)
        contents << public_key.content
      end
      break if cursor.nil?
    end
    expect(contents.length).must_be(:>=, 1)
  end
end

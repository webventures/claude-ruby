# frozen_string_literal: true

require 'minitest/autorun'
require 'minitest/mock'
require 'claude/client'

class TestClaudeMessages < Minitest::Test
  Response = Struct.new(:code, :body)
  API_KEY = 'local-test-key'
  API_BASE = 'https://api.anthropic.com/v1'

  def setup
    @client = Claude::Client.new(API_KEY)
    @messages = @client.user_message('Hello')
  end

  def test_messages_posts_json_to_anthropic_without_following_redirects
    body = { 'content' => [{ 'type' => 'text', 'text' => 'Hello back' }] }
    transport = lambda do |url, options|
      assert_equal "#{API_BASE}/messages", url
      assert_equal API_KEY, options.fetch(:headers).fetch('x-api-key')
      assert_equal 'application/json', options.fetch(:headers).fetch('Content-Type')
      assert_equal '2023-06-01', options.fetch(:headers).fetch('anthropic-version')
      assert_equal false, options.fetch(:follow_redirects)
      assert_equal 60, options.fetch(:timeout)
      assert_equal({ 'model' => Claude::Model::CLAUDE_DEFAULT,
                     'messages' => [{ 'role' => 'user', 'content' => 'Hello' }],
                     'max_tokens' => 4096, 'system' => 'You are a helpful assistant.' },
                   JSON.parse(options.fetch(:body)))
      Response.new(200, JSON.generate(body))
    end

    HTTParty.stub(:post, transport) do
      response = @client.messages(@messages)
      assert_equal body, response
      assert_equal 'Hello back', @client.parse_response(response)
    end
  end

  def test_messages_accepts_explicit_default_endpoint_and_request_options
    client = Claude::Client.new(API_KEY, endpoint: API_BASE, timeout: 20)
    transport = lambda do |url, options|
      assert_equal "#{API_BASE}/messages", url
      assert_equal 5, options.fetch(:timeout)
      json = JSON.parse(options.fetch(:body))
      assert_equal Claude::Model::CLAUDE_CHEAPEST, json.fetch('model')
      assert_equal 100, json.fetch('max_tokens')
      assert_equal 0.5, json.fetch('temperature')
      Response.new(200, '{}')
    end

    HTTParty.stub(:post, transport) do
      client.messages(@messages, model: Claude::Model::CLAUDE_CHEAPEST, max_tokens: 100, temperature: 0.5, timeout: 5)
    end
  end

  def test_messages_raises_the_api_error
    error_body = { type: 'error', error: { type: 'invalid_request_error', message: 'Invalid model' } }
    HTTParty.stub(:post, Response.new(400, JSON.generate(error_body))) do
      error = assert_raises(StandardError) { @client.messages(@messages) }
      assert_includes error.message, 'invalid_request_error'
      assert_includes error.message, 'Invalid model'
    end
  end

  def test_messages_rejects_a_redirect_before_parsing_its_body
    HTTParty.stub(:post, Response.new(307, '')) do
      error = assert_raises(StandardError) { @client.messages(@messages) }
      assert_match(/redirect/i, error.message)
    end
  end

  def test_rejects_an_unsupported_endpoint_before_sending_a_request
    HTTParty.stub(:post, ->(*) { flunk 'Unexpected HTTP request' }) do
      assert_raises(ArgumentError) { Claude::Client.new(API_KEY, endpoint: 'https://example.test/v1') }
    end
  end

  def test_inspect_keeps_the_api_key_private
    refute_includes @client.inspect, API_KEY
  end

  def test_user_message
    assert_equal [{ role: 'user', content: 'Hello' }], @messages
  end
end

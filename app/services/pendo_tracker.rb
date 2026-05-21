require "net/http"
require "uri"
require "json"

class PendoTracker
  PENDO_TRACK_URL = "https://data.pendo-dev.pendo-dev.com/data/track".freeze
  PENDO_INTEGRATION_KEY = "171f34bc-1d91-4034-859e-2076c57cfa30".freeze

  def self.track(event:, visitor_id: "system", account_id: "system", properties: {}, context: {})
    payload = {
      type: "track",
      event: event,
      visitorId: visitor_id,
      accountId: account_id,
      timestamp: (Time.now.to_f * 1000).to_i,
      properties: properties,
      context: context
    }

    Thread.new do
      begin
        uri = URI.parse(PENDO_TRACK_URL)
        http = Net::HTTP.new(uri.host, uri.port)
        http.use_ssl = true
        http.open_timeout = 5
        http.read_timeout = 5

        request = Net::HTTP::Post.new(uri.path)
        request["Content-Type"] = "application/json"
        request["x-pendo-integration-key"] = PENDO_INTEGRATION_KEY
        request.body = payload.to_json

        http.request(request)
      rescue StandardError => e
        Rails.logger.warn("[PendoTracker] Failed to send event '#{event}': #{e.message}")
      end
    end
  end
end

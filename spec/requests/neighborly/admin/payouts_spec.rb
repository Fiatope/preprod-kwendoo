require 'rails_helper'

RSpec.describe "Neighborly::Admin::Payouts", type: :request do
  describe "GET /index" do
    it "returns http success" do
      get "/neighborly/admin/payouts/index"
      expect(response).to have_http_status(:success)
    end
  end

end

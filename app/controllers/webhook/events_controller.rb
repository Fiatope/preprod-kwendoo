module Webhook
  class EventsController < ApplicationController
    skip_before_action :verify_authenticity_token

    def create
      EventReceiver.new(params).process_request
      render nothing: true
    end


    # http://www.kwendoo.com/webhooks/mangopay_hook?EventType=PAYOUT_NORMAL_FAILED&RessourceId=123456
    # http://www.kwendoo.com/webhooks/mangopay_hook
    # PAYOUT_NORMAL_FAILED, PAYOUT_REFUND_CREATED, PAYOUT_REFUND_FAILED
    def mangopay_hook
      PayoutsMailer.prepare(params["EventType"], params["RessourceId"]).deliver
      render json: { success: true }, status: 200
    end

  end
end
module Neighborly::Admin
  class PayoutsController < ApplicationController
    inherit_resources
    has_scope :by_user_id, :by_key, :user_name_contains, :user_email_contains, :payer_email_contains, :project_name_contains, :confirmed, :with_state, :by_value
    has_scope :credits, type: :boolean
    has_scope :between_values, using: [ :start_at, :ends_at ], allow_blank: true
    actions :index

    protected

    def collection
      @payouts = apply_scopes(end_of_association_chain).order("payouts.created_at DESC").page(params[:page]) || []
    end

    def permitted_params
      params.permit({ payout: Payout.attribute_names.map(&:to_sym) })
    end
  end
end

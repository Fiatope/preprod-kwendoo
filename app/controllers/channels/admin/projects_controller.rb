module Channels::Admin
  class ProjectsController < BaseController
    has_scope :by_id, :pg_search, :user_name_contains, :order_by, :with_state
    has_scope :between_created_at, using: [ :start_at, :ends_at ], allow_blank: true

    before_action do
      @total_projects =  channel.projects.size
    end

    # [:approve, :launch, :reject, :push_to_draft, :push_to_request_funds, :push_to_fraud_suspiscion, :push_to_paid, :cancel].each do |name|
    [:approve, :launch, :reject, :push_to_draft, :push_to_request_funds, :push_to_fraud_suspiscion, :cancel].each do |name|
      define_method name do
        @project    = channel.projects.find_by_permalink!(params[:id])

        if name.to_s == "push_to_paid"
          PayoutWorker.perform_async(@project.id)
        else
          @project.send("#{name.to_s}!")
        end
        
        redirect_back(fallback_location: root_path)
      end
    end

    protected

    def begin_of_association_chain
      channel
    end

    def collection
      @projects = apply_scopes(channel.projects.page(params[:page]))
    end
  end
end

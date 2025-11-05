class PayoutWorker
  include Sidekiq::Worker
  sidekiq_options retry: false

  # def perform(project_id, requestor_id)
  #   Payout.complete!(project_id)
  # end

  def perform(project_id)
    project = Project.find(project_id)
    project.process_payout
  end
end

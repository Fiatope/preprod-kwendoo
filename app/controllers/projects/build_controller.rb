class Projects::BuildController < ApplicationController
  include Wicked::Wizard

  steps :step1, :step2, :step3, :step4, :verify

  before_action :fetch_project
  after_action :save_project

  def show
    redirect_to new_user_session_path and return unless user_signed_in?
    render_wizard
  end

  def update
    redirect_to new_user_session_path and return unless user_signed_in?
    @project.assign_attributes(permitted_params[:project])

    # Only save project on last step; meanwhile the cache keep it
    if step == :verify
      render_wizard @project
    else
      Rails.logger.debug("Skiping wicked save, step: #{step}, last step: #{Wicked::LAST_STEP}, finish step: #{Wicked::FINISH_STEP}")
      @skip_to = @next_step
      render_wizard
    end
  end

  def redirect_to_finish_wizard(options = {}, params = {})
    Rails.logger.debug("## Saving draft for notification")
    Rails.logger.debug("## #{@project.inspect}")
    Rails.cache.write("project_#{@project.id}_draft", @project, expires_in: 12.hours)

    Rails.logger.debug('## Removing draft for form')
    Rails.cache.delete(project_cache_key)
    super(params.merge({ notice: "Votre projet a été créé! Nous vous reviendrons sous 72h. En attendant peaufinez votre présentation"}))
  end

  def finish_wizard_path
    project_path(@project)
  end

  private

  def project_cache_key
    "project_draft_#{current_user.try(:id)}"
  end

  def fetch_project
    @project = Rails.cache.fetch(project_cache_key, expires_in: 12.hours) do
      Project.new(user: current_user, campaign_type: :all_or_none)
    end

    authorize @project
  end

  def save_project
    Rails.cache.write(project_cache_key,  @project) unless step == Wicked::FINISH_STEP
  end

  def permitted_params
    permitted = policy(@project || Project).permitted_attributes
    
    permitted[:project] << [:description, :how_knows_fiatope, :how_knows_crowdfunding, :already_did_crowdfunding]
    permitted[:project] << [:how_many_contributors, :how_much_contribute, :contributors_from_where, :enrollment_strategy]
    Project::CROWDFUNDING_SOCIAL_NETWORKS.each do |network|
      permitted[:project] << [network, "#{network}_followers"]
    end
    permitted[:project] << [:need_support, :join_follow_program, :organization, :organization_type, :organization_description, :organization_created_at, :organization_in_incubateur, :organization_funding]

    params.permit(permitted)
  end
end

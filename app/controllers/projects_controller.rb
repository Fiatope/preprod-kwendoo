# coding: utf-8
class ProjectsController < ApplicationController
  after_action :verify_authorized, except: [:index, :video, :video_embed, :embed,
                                            :embed_panel, :comments, :budget, :english, :spanish, :german, :mail_all,
                                            :reward_contact, :send_reward_email,
                                            :start, :new, :change_featured, :refund_all_contributions, :request_funds_by_user]

  before_action :has_mangopay_prerequisites, only: [:new, :create]

  respond_to :html, :json

  def new
    unless user_signed_in?
      redirect_to new_user_session_path(partner: params[:partner])
    else
      @project = Project.new(user: current_user)
      authorize @project

      if params[:partner]
        @partner = Partner.find(params[:partner])

        if @partner.permalink == 'smallbizz'
          @category = Category.find_by(name_fr: 'Entrepreneuriat')

          puts '------@category------'
          puts @category.inspect
          puts '------@category------'

        end

        render layout: 'application_partner' and return
      end

    end
  end

  def index
    unless params[:locale]
      if request.env['HTTP_ACCEPT_LANGUAGE'].present? && request.env['HTTP_ACCEPT_LANGUAGE'].start_with?('fr')
        redirect_to url_for(locale: 'fr')
      else
        redirect_to url_for(locale: 'en')
      end
    end

    projects_vars = {
      coming_soon: :soon,
      ending_soon: :expiring,
      featured:    :featured,
      recommended: :recommends,
      successful:  :successful
    }

    projects_vars.each do |var_name, scope|
      instance_variable_set "@#{var_name}", ProjectsForHome.send(scope)
    end

    @featured = Project.featured.last(3)

    @projects_to_show_on_home_page = Project.projects_to_show_on_home_page

    @released = Project.released.last(3)
    @successful = @successful.take(2) if browser.device.mobile?
    @channels = Channel.with_state('online').order('RANDOM()').limit(4)
    @press_assets = PressAsset.order('created_at DESC').limit(5)
  end

  # GET - Special page for ENSAM
  def partner_index
    # @_policy_authorized = true
    authorize resource
    @featured = Partner.first.projects.order(student_number: :asc)
    @press_assets = PressAsset.order('created_at DESC').limit(5)
    @partner = Partner.find_by_permalink('ensam')
    render layout: 'application_partner'
  end

  # GET - Special page for ENSAM
  def partner_index_2018
    # @_policy_authorized = true
    authorize resource
    @featured = Partner.last.projects.order(student_number: :asc)
    @press_assets = PressAsset.order('created_at DESC').limit(5)
    @partner = Partner.find_by_permalink('ensam')
    render layout: 'application_partner'
  end



  def create
    @project = Project.new(permitted_params[:project])
    @project.user = current_user
  
    # Associer le partenaire si présent
    if params[:project][:partner_id].present?
      @partner = Partner.find(params[:project][:partner_id])
    end

    if @partner
      @project.partner = @partner
    end
  
    @project.address_state = @project.country.capitalize
    authorize @project
  
    if @project.save
      # Envoi du mail après création réussie
      NotificationsMailer.project_created_user(@project).deliver_now
  
      puts "------create SUCCESS------"
      puts @project.inspect
      respond_with @project, location: success_project_path(@project)
    else
      puts "------create FAILED------"
      puts @project.errors.full_messages
      respond_with @project
    end
  end
  

  # def create
  #   # @project = Project.new(permitted_params[:project].merge(user: current_user))
  #   @project = Project.new(permitted_params[:project])
  #   @project.user = current_user

  #   if params[:project][:partner_id].present?
  #     @partner = Partner.find(params[:project][:partner_id])

  #     if @partner
  #       @project.partner = @partner
  #     end

  #   end

  #   @project.address_state = @project.country.capitalize
  #   authorize @project

  #   puts "------create------"
  #   puts @project
  #   puts @project.valid?

  #   puts @project.errors.inspect

  #   puts @project.save
  #   puts "------create------"

  #   # @project.save
  #   respond_with @project, location: success_project_path(@project)
  # end

  def success
    authorize resource
    if resource.partner.present?
      @partner = Partner.find(resource.partner_id)
      render layout: 'application_partner'
    end
  end

  def presuccess
    authorize resource
  end

  def edit
    authorize resource
    @project = resource
    if resource.partner.present?
      @partner = Partner.find(resource.partner_id)
      render layout: 'application_partner' and return
    else
      respond_with resource
    end
  end

  def update
    authorize resource

    @project = Project.update(resource.id, permitted_params[:project])
    @project.address_state = @project.country.capitalize
    authorize @project

    respond_to do |format|
      if @project.save
        flash[:notice] = 'Cagnotte modifié avec succès.'
        format.html { redirect_to project_path(@project) }
        format.json { render json: @project}
      else
        format.html { render action: "edit" }
      end
    end
  end

  def mailing
    # @_policy_authorized = true if current_user.admin
    authorize resource if current_user.admin
    @project = resource
    if params[:tips] || params[:cni] || params[:non_lisible_ID] || params[:cni_organ] || params[:pot_payed] || params[:contrib_echec] || params[:cagnot_CAD] || params[:cagnot_prolong] || params[:relance_anciennes_cagnottes]
      NotificationsMailer.tips(@project).deliver_now if params[:tips]
      NotificationsMailer.cni_organ(@project).deliver_now if params[:cni_organ]
      NotificationsMailer.cni(@project).deliver_now if params[:cni]
      NotificationsMailer.pot_payed(@project).deliver_now if params[:pot_payed]
      NotificationsMailer.cagnot_prolong(@project).deliver_now if params[:cagnot_prolong]
      NotificationsMailer.cagnot_CAD(@project).deliver_now if params[:cagnot_CAD]
      NotificationsMailer.contrib_echec_tech(@project).deliver_now if params[:contrib_echec_tech]
      NotificationsMailer.contrib_echec(@project).deliver_now if params[:contrib_echec]
      NotificationsMailer.non_lisible_ID(@project).deliver_now if params[:non_lisible_ID]
      NotificationsMailer.relance_anciennes_cagnottes(@project).deliver_now if params[:relance_anciennes_cagnottes]

      flash.notice = 'Mail correctement envoyé'
      redirect_back(fallback_location: root_path)
    end
  end

  def change_featured
    @project = resource
    if @project.featured
      @project.featured = false
    else
      @project.featured = true
    end
    redirect_back(fallback_location: root_path) if @project.save
  end

  # POST To refund all contributions of the project and change pledged of project
  def refund_all_contributions
    @project = resource
    @project.push_to_fraud_suspiscion
    @project.contributions.each do |contribution|
      if contribution.mangopay_refund
        contribution.state = 'refunded'
        if contribution.save
          @project.project_total.pledged -= contribution.value
          @project.project_total.save
        end
      end
    end
    
    redirect_back(fallback_location: root_path)
  end

  # POST In projects/pay 
  def request_funds_by_user
    @project = resource
    if current_user == @project.user || current_user.admin?
      if @project.can_push_to_request_funds?
        @project.push_to_request_funds
        @project.request_funds_date = Time.zone.now
        NotificationsMailer.delivered_message(@project).deliver_now if @project.save
        # Translation available in locales/modules/controllers.(en/fr).yml
        flash.notice = t('controllers.projects.request_funds_by_user.success')
      end
    end

    redirect_back(fallback_location: root_path)
  end

  def show
    authorize resource
    set_facebook_url_admin(resource.user)
    render :about if request.xhr?
    if resource.partner.present?
      @partner = Partner.find(resource.partner_id)
      render layout: 'application_partner' and return
    end
    if @project.id == 1053
      @bg_sm = 'bg-small'
    end
  end

  def comments
    @project = resource

    if resource.partner.present?
      @partner = Partner.find(resource.partner_id)
      render layout: 'application_partner' and return
    end
  end

  def pay
    authorize resource
    @project = resource
    if resource.partner.present?
      @partner = Partner.find(resource.partner_id)
      render layout: 'application_partner' and return
    else
      respond_with resource
    end
  end

  def launch
    authorize resource
  end

  def greeting_card
    authorize resource
    respond_to do |format|
      format.pdf { render pdf: 'greeting_card', orientation: 'Landscape', margin: { top: 0, left: 0, right: 0, bottom: 0 } }
    end
  end

  def english
    if resource.partner.present?
      @partner = Partner.find(resource.partner_id)
      render layout: 'application_partner' and return
    else
      @project = resource
    end
  end
  
  def spanish
    if resource.partner.present?
      @partner = Partner.find(resource.partner_id)
      render layout: 'application_partner' and return
    else
      @project = resource
    end
  end

  def german
    if resource.partner.present?
      @partner = Partner.find(resource.partner_id)
      render layout: 'application_partner' and return
    else
      @project = resource
    end
  end

  def reports
    authorize resource

    if resource.partner.present?
      @partner = Partner.find(resource.partner_id)
      render layout: 'application_partner' and return
    end
  end

  def budget
    @project = resource

    if resource.partner.present?
      @partner = Partner.find(resource.partner_id)
      render layout: 'application_partner' and return
    end
  end


  %w(embed video_embed).each do |method_name|
    define_method method_name do
      @title = resource.name
      render layout: 'embed'
    end
  end

  def embed_panel
    @project = resource
    render layout: !request.xhr?
  end

  def start
    @projects = ProjectsForHome.successful[0..3]
    @channel  = channel.decorate if channel
  end

  private

  def permitted_params
    puts '------permitted_params------'
    puts policy(@project || Project).permitted_attributes
    puts '------permitted_params------'

    params.permit(policy(@project || Project).permitted_attributes)
  end

  def resource
    @project ||= Project.find_by_permalink!(params[:id])
  end

  def has_project_prerequisites?
    current_user.try(:mobile_phone).present?
  end

  def has_mangopay_prerequisites
    if user_signed_in?
      if current_user.light_authentication_ready? && has_project_prerequisites?
        return true
      else
        messages = []
        messages << t('projects.new.not_mangopay_ready') unless current_user.light_authentication_ready?
        messages << t('projects.new.missing_mobile_phone_for_new_project') unless has_project_prerequisites?
        flash.alert = messages.join('<br/>').html_safe 
        redirect_to edit_user_path(current_user, redirect_url: new_project_path(partner: params[:partner])) and return false
      end
    else
      redirect_to new_user_session_path(partner: params[:partner])
    end
  end
end

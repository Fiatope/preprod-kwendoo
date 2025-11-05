class StaticController < ApplicationController

  def terms
    render layout: false if request.xhr?
  end

  def privacy
    render layout: false if request.xhr?
  end

  def how_it_works; end
  def start_terms; end
  def start; end
  def faq; end
  def presse; end
  def dons; end

  def potdedepart
    if params[:locale] == 'en'
      render template: "static/en-potdedepart"
    else
      render template: "static/fr-potdedepart"
    end
  end

  def cagnottemariage
    if params[:locale] == 'en'
      render template: "static/en-cagnottemariage"
    else
      render template: "static/fr-cagnottemariage"
    end
  end

  def cagnottesuisse
    if params[:locale] == 'en'
      render template: "static/en-cagnottesuisse"
    else
      render template: "static/fr-cagnottesuisse"
    end
  end

  def cagnottebabyshower
    if params[:locale] == 'en'
      render template: "static/cagnottebabyshower.en"
    else
      render template: "static/cagnottebabyshower.fr"
    end
  end

  def learn
    @presenter = LearnPagePresenter.new
  end

  def thank_you
    contribution = Contribution.find session[:thank_you_contribution_id]
    redirect_to [contribution.project, contribution]
  end

  def send_all_mails
    pro = Project.all
    if params[:email][:sujet] != "" && params[:email][:message] != ""
      pro.each do |p| 
        if p[:state] == "online"
          user = User.find(p[:user_id])
          NotificationsMailer.mail_for_all(user, params[:email][:sujet], params[:email][:message]).deliver
        end
      end
    end
    redirect_to '/admin'
    # redirect_back(fallback_location: root_path)
  end

  def sitemap
    # TODO: update this sitemap to use new homepage logic
    @home_page    ||= Project.includes(:user, :category).visible.limit(6)
    @expiring     ||= Project.includes(:user, :category).visible.expiring.not_expired.order("created_at DESC").limit(3)
    @recent       ||= Project.includes(:user, :category).visible.not_expiring.not_expired.where("projects.user_id <> 7329").order('created_at DESC').limit(3)
    @successful   ||= Project.includes(:user, :category).visible.successful.order("created_at DESC").limit(3)
  end

end

# coding: utf-8
class PartnersController < ApplicationController
  before_action do
    unless action_name == 'show' || action_name == 'admin' || action_name == 'smallbizz'
      unless current_user && current_user.admin?
        redirect_to root_path, notice: 'Seuls les admins ont accès à cette page'
      else
        true
      end
    else
      true
    end
  end

  def index
    @partners = Partner.all
  end

  def new
    @partner = Partner.new
  end

  def edit
    @partner = Partner.find(params[:id])
  end

  def show
    @partner = Partner.find_by_permalink(params[:id].try(:parameterize))

    if @partner.permalink == 'smallbizz'
      @category = Category.find_by(name_fr: 'Entrepreneuriat')
      @featured_projects = Project.where("featured = ? AND category_id = ?", true, @category.id).where("state NOT IN (?)", ['canceled'])
    else
      @featured_projects = Project.where("featured = ? AND partner_id = ?", true, @partner.id).where("state NOT IN (?)", ['canceled'])
    end

    render layout: 'application_partner' and return
  end

  def smallbizz
    @partner = Partner.find_by_permalink('smallbizz')

    @category = Category.find_by(name_fr: 'Entrepreneuriat')
    @featured_projects = Project.where("featured = ? AND category_id = ?", true, @category.id).where("state NOT IN (?)", ['canceled'])
        
    render :template => "partners/show", layout: 'application_partner' and return
  end

  def create
    @partner = Partner.new(permitted_params[:partner])
    if @partner.save
      redirect_to edit_all_partners_path, notice: "Partenaire créé"
    else
      render :new, notice: "Ce partenaire n'a pas pu être créé"
    end
  end

  def update
    @partner = Partner.find(params[:id])
    @partner.assign_attributes(permitted_params[:partner])
    if @partner.save
      redirect_to edit_all_partners_path, notice: "Partenaire mis à jour avec succès"
    else
      render :new, notice: "Ce partenaire n'a pas pu être modifié"
    end
  end

  def admin
    @partner = Partner.find_by_permalink(params[:id].try(:parameterize))
    if user_signed_in?
      if current_user.admin? || current_user.admin_partner.include?(@partner.id)
        @projects = Project.where(partner_id: @partner.id)
        render layout: 'application_partner' and return
      else
        redirect_to root_path
      end
    else
      redirect_to root_path
    end
  end

  private
  def permitted_params
    params.permit(policy(@partner || Partner).permitted_attributes)
  end

end

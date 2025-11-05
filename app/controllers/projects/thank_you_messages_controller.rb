class Projects::ThankYouMessagesController < ApplicationController

  def new
    @project           = parent
    @thank_you_message = parent.thank_you_messages.build
    authorize @thank_you_message
  end

  def create
    @thank_you_message = ThankYouMessage.new(permitted_params[:thank_you_message].
                         merge(project: parent))
    authorize @thank_you_message
    if @thank_you_message.save
      flash.notice = I18n.t('controllers.thank_you_messages.created')
      redirect_to @thank_you_message.project
    else
      render :new
    end
  end

  private
  def permitted_params
    params.permit(policy(@thank_you_message || ThankYouMessage).permitted_attributes)
  end

  def parent
    @parent ||= Project.find_by_permalink!(params[:project_id])
  end

end

class MessagesController < ApplicationController
  def new
    @message = Message.new
    @email_contact = ENV['EMAIL_CONTACT']
  end

  def create
    @message = Message.new(params[:message])
    @project = Project.find(@message.project_id) if @message.project_id.present?
    if verify_recaptcha(model: @message) && @message.deliver
      if @message.project_id.present?
        if @project.can_push_to_request_funds?
          @project.push_to_request_funds
          @project.request_funds_date = Time.zone.now
          NotificationsMailer.delivered_message(@project).deliver if @project.save
        end
      end
      render :thank_you
    else
      render :new
    end
  end

end

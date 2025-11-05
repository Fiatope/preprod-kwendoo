class NotificationsMailer < ActionMailer::Base
  layout 'email'
  default from: 'contact@kwendoo.com'

  def notify(notification)
    @notification = notification
    address = Mail::Address.new @notification.origin_email
    address.display_name = @notification.origin_name
    subject = render_to_string(template: "notifications_mailer/subjects/#{@notification.template_name}.#{@notification.locale}")
    attachments['CGU_Kwendoo_vf.pdf'] = File.read('./app/assets/images/CGU_Kwendoo_vf.pdf') if @notification.template_name == 'Validation de votre inscription'

    if @notification.template_name == 'payment_confirmed'
      @contribution = @notification.contribution
        I18n.with_locale(@notification.locale) do
          attachments['KwendooReceipt.pdf'] = WickedPdf.new.pdf_from_string(
            render_to_string(
              pdf: "Facture No. #{@contribution.id}",
              page_size: 'A4',
              template: 'projects/contributions/receipt.pdf.html.slim',
              layout: "application_receipt.pdf.html.slim",
              orientation: "Landscape",
              lowquality: true,
              zoom: 1,
              dpi: 75
            )
          )
        end
    end

    params = {
      from: address.format,
      to: @notification.user.email,
      subject: subject,
      template_name: @notification.template_name
    }

    muted_templates = ['new_user_registration', 'project_visible', 'project_paid', 'project_owner_contribution_confirmed', 'project_owner_contribution_canceled']

    if (@notification.bcc.present? || ENV['EMAIL_PAYMENTS'].present?) &&
      !(muted_templates.include?(@notification.template_name))

      params.merge!({ bcc: @notification.bcc || ENV['EMAIL_PAYMENTS'] })
    end

    m = nil
    I18n.with_locale(@notification.locale) do
      m = mail(params)
    end
    m
  end

  def project_state_changed(project)
    @project = project
    mail(from: ENV['EMAIL_SYSTEM'], to: ENV['EMAIL_SYSTEM'], subject: "État de la cagnotte #{@project.name} modifiée")
  end

  def project_created_partner(project, partner)
    @project = project
    mail(from: ENV['EMAIL_SYSTEM'], to: partner.email, subject: "Nouvelle cagnotte créée")
  end

  def mail_for_all(user, sujet, message)
    @username = user.display_name
    @message = message
    mail(from: ENV['EMAIL_CONTACT'], to: user.email, subject: sujet)
  end

  def delivered_message(project)
    @project = project
    mail(from: ENV['EMAIL_CONTACT'], to: @project.user.email, subject: t('notification_mailer.delivered_message.subject'))
  end

  def tips(project)
    @project = project
    mail(from: ENV['EMAIL_CONTACT'], to: @project.user.email, subject: t('notification_mailer.tips.subject'))
  end

  def cni(project)
    @project = project
    mail(from: ENV['EMAIL_CONTACT'], to: @project.user.email, subject: t('notification_mailer.cni.subject'))
  end

  def non_lisible_ID(project)
    @project = project
    mail(from: ENV['EMAIL_CONTACT'], to: @project.user.email, subject: t('notification_mailer.non_lisible_ID.subject'))
  end

  def cni_organ(project)
    @project = project
    mail(from: ENV['EMAIL_CONTACT'], to: @project.user.email, subject: t('notification_mailer.cni_organ.subject'))
  end

  def pot_payed(project)
    @project = project
    mail(from: ENV['EMAIL_CONTACT'], to: @project.user.email, subject: t('notification_mailer.pot_payed.subject'))
  end

  def contrib_echec(project)
    @project = project
    mail(from: ENV['EMAIL_CONTACT'], to: @project.user.email, subject: 'Votre avis nous intéresse!!!')
  end

  def cagnot_prolong(project)
    @project = project
    mail(from: ENV['EMAIL_CONTACT'], to: @project.user.email, subject: t('notification_mailer.cagnot_prolong.subject'))
  end

  def cagnot_CAD(project)
    @project = project
    mail(from: ENV['EMAIL_CONTACT'], to: @project.user.email, subject: t('notification_mailer.cagnot_CAD.subject'))
  end

  def contrib_echec_tech(project)
    @project = project
    mail(from: ENV['EMAIL_CONTACT'], to: @project.user.email, subject: t('notification_mailer.contrib_echec.subject'))
  end

  def relance_anciennes_cagnottes(project)
    @project = project
    mail(from: ENV['EMAIL_CONTACT'], to: @project.user.email, subject: "Paiement de votre cagnotte: Besoin d'informations.")  # t('notification_mailer.contrib_echec.subject')
  end

  def project_created_user(project)
    @project = project
    @notification = OpenStruct.new(project: project)
    mail(
      from: ENV['EMAIL_CONTACT'] || 'contact@kwendoo.com',
      to: @project.user.email,
      subject: t('notification_mailer.project_created_user.subject'),
      template_name: 'project_visible'
    )
  end

  def notify_owner_of_new_contribution(project, contribution)
    @project = project
    @contribution = contribution

    mail(
      from: ENV['EMAIL_CONTACT'] || 'contact@kwendoo.com',
      to: @project.user.email,
      subject: t('notification_mailer.contrib_received_project.subject'),
      template_name: 'new_contribution'
    )
  end

  # def notify_user_signup(user)
  #   @user = user
  #   mail(
  #     from: ENV['EMAIL_CONTACT'] || 'contact@kwendoo.com',
  #     to: @user.email,
  #     subject: t('notification_mailer.user_signup.subject'),
  #     template_name: 'user_signup'
  #   )
  # end

end

begin
  case ENV['ENVIRONMENT_NAME']
  when 'production'
    ActionMailer::Base.default 'Content-Transfer-Encoding' => 'quoted-printable'

    ActionMailer::Base.delivery_method = :sendgrid_actionmailer
    ActionMailer::Base.sendgrid_actionmailer_settings = {
      api_key: ENV['SENDGRID_API_KEY'],
      raise_delivery_errors: true
    }

    ActionMailer::Base.default_url_options = { host: 'kwendoo.com', protocol: 'https' }
    ActionMailer::Base.perform_deliveries = true
    ActionMailer::Base.raise_delivery_errors = true

  when 'preproduction'
    #preprod
    ActionMailer::Base.delivery_method = :test
    ActionMailer::Base.perform_deliveries = false
    ActionMailer::Base.raise_delivery_errors = false

  else # development
    ActionMailer::Base.smtp_settings = {
      address: "localhost",
      port: 1025
    }

    ActionMailer::Base.delivery_method = :smtp
    ActionMailer::Base.perform_deliveries = true
    ActionMailer::Base.raise_delivery_errors = true
  end
rescue => e
  Rails.logger.error "Error config mailer : #{e.message}"
end
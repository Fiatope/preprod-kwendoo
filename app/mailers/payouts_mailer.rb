class PayoutsMailer < ActionMailer::Base
  layout 'email'

  # def prepare(payouts_with_error)
  #   address = Mail::Address.new "no-reply@kwendoo.com"
  #   address.display_name = "Rapports automatisés pour KWENDOO"
  #   subject = "Erreur de Payouts - Rapport Quotidien"
  #   @payouts_with_error = payouts_with_error

  #   params = {
  #     from: address.format,
  #     to: "contact@kwendoo.com",
  #     subject: subject,
  #     template_name: "payout_errors_report"
  #   }

  #   m = mail(params)
  #   m
  # end

  def prepare(event_type, resource_id)
    address = Mail::Address.new "no-reply@kwendoo.com"
    address.display_name = "Rapports automatisés pour KWENDOO"
    subject = "[KWENDOO][MANGOPAY] Erreur liée aux Payouts"
    @event_type = event_type
    @resource_id = resource_id
    
    params = {
      from: address.format,
      to: "userkwendoo@gmail.com",
      subject: subject,
      template_name: "mangopay_hook_email"
    }
    m = mail(params)
    m
  end
end

Pony.options = {
  :to => 'contact@kwendoo.com',
  :via => :smtp,
  :via_options => {
    :address => Configuration[:SENDGRID_ADDRESS],
    :port => Configuration[:SENDGRID_PORT],
    :authentication => :plain,
    :user_name => Configuration[:SENDGRID_USERNAME],
    :password => Configuration[:SENDGRID_PASSWORD],
    :domain => 'kwendoo.com',
    #:enable_starttls_auto => false,
  }
}

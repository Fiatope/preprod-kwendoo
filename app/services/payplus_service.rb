class PayplusService < ApplicationService

  # attr_accessor :contribution

  # def initialize(contribution)
  #   @contribution = contribution
  #   @currency = (Rails.env.development? ? "OUV" : "XAF")
  # end

  def initialize

  end


  def contact_api
  	url = "https://app.payplus.africa/pay/v01/redirect/checkout-invoice/create"

  	payload = {
		  'commande' => {
		    'invoice' => {
		      'items' => [
		        {
		          'name' => "Article 1",
		          'description' => "Article test",
		          'quantity' => 1,
		          'unit_price' => 950,
		          'total_price' => 950
		        }
		      ],
		      'total_amount' => 950,
		      'devise' => 'xof',
		      'description' => "Description du contenu de la facture",
		    },
		    'store' => {
		    
		  'name' => "Kwendoo",
		      'website_url' => "http://127.0.0.1:3000"
		    },
		    'actions' => {
		      'cancel_url' => "http://127.0.0.1:3000",
		      'return_url' => "http://127.0.0.1:3000",
		      'callback_url' => "http://127.0.0.1:3000"
		    },
		    'custom_data' => {
		      'rubrique 1' => "valeur_de_la_rubrique_1",
		      'rubrique 2' => "valeur_de_la_rubrique_2"
		    }
		  }
		}

  	# resp = Faraday.post(url, JSON[payload]) do |req|
  	# 	req.params['limit'] = 100
		 #  req.headers['Content-Type'] = 'application/json'
		 #  req.headers['Apikey'] = ENV['PAYPLUS_APP_KEY']
		 #  req.headers['Authorization'] = "Bearer #{ENV['PAYPLUS_API_TOKEN']}"	
		  
		 #  puts "*"*50
		 #  puts "Bearer #{ENV['PAYPLUS_API_TOKEN']}"

  	# end

  	# resp = Faraday.get "http://www.google.fr"

  	# puts "status == " + resp.status

		#uri = URI("https://app.payplus.africa/pay/v01/redirect/checkout-invoice/create")
		uri = URI("https://app.payplus.africa/pay/v01/straight/checkout-invoice/create")
    header = { "Authorization" => "Bearer #{ENV['PAYPLUS_API_TOKEN']}",
    					 "ApiKey" => ENV['PAYPLUS_API_KEY'],
    					 "Accept" => "application/json",
    					 "Content-Type" => "application/json" }

    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    request = Net::HTTP::Post.new(uri.request_uri, header)

    host = [ENV['HOST'], (ENV['PORT'].present? ? ENV['PORT'] : 3000)].join(":")
    return_url = "127.0.0.1:3000"
    cancel_url = "127.0.0.1:3000"
    notif_url = "127.0.0.1:3000"
    request.body = JSON[payload]

    response = http.request(request)
    response_json = JSON.parse(response.body)

    puts "*"*50
    puts response.inspect
    response_json = JSON.parse(response.body)
    puts response_json
    puts "*"*50


  end

end

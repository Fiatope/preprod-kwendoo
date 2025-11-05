class CreatePayplus < ActiveRecord::Migration
  def change
    create_table :payplus do |t|
	  	t.string :reference
	    t.string :status_string
	    t.string :payement_url
	    t.string :invoice_token
    end
  end
end

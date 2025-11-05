class AddAddressDetailsToBankAccounts < ActiveRecord::Migration
  def change
    change_table :bank_informations do |t|
      t.string :owner_city
      t.string :owner_region
      t.string :owner_postal_code 
    end
  end
end

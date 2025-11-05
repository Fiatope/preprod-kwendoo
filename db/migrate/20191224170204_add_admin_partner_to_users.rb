class AddAdminPartnerToUsers < ActiveRecord::Migration
  def change
    add_column :users, :admin_partner, :integer, array: true, DEFAULT: []
  end
end

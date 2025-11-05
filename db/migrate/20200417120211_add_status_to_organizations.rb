class AddStatusToOrganizations < ActiveRecord::Migration
  def change
    add_column :organizations, :status,                :string
    add_column :organizations, :proof_of_registration, :string
  end
end

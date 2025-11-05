class AddLogoKwendooToPartners < ActiveRecord::Migration
  def change
    add_column :partners, :logo_kwendoo, :boolean, DEFAULT: false
  end
end

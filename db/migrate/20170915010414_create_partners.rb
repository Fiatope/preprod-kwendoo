class CreatePartners < ActiveRecord::Migration
  def change
    create_table :partners do |t|
      t.text :name, null: false
      t.integer :category_id
      t.integer :goal
      t.text :about, null: false
      t.string :headline, null: false
      t.string :permalink
      t.date :online_date
      t.string :uploaded_image
      t.float :latitude
      t.float :longitude
      t.string :hero_image
      t.string :currency, default: "EUR"
      t.string :primary_theme_color
    end

    change_table :projects do |t|
      t.integer :partner_id, index: true
    end

    change_table :users do |t|
      t.integer :partner_id, index: true
    end
  end
end

class AddOfficialDocument2ToUsers < ActiveRecord::Migration
  def change
    change_table :users do |t|
      t.string :official_document2
    end
  end
end

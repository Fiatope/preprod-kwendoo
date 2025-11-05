class AddOfficialDocumentToUsers < ActiveRecord::Migration
  def change
    change_table :users do |t|
      t.string :official_document
    end
  end
end

class CreateThankYouMessages < ActiveRecord::Migration
  def change
    create_table :thank_you_messages do |t|
      t.string  :subject
      t.string  :body
      t.boolean :dismissed
      t.integer :project_id, index: true
    end
  end
end

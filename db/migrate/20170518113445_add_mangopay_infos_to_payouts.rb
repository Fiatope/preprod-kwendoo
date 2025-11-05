class AddMangopayInfosToPayouts < ActiveRecord::Migration
  def change
    change_table :payouts do |t|
      t.string    :mangopay_id, foreign_key: false 
      t.string    :status
      t.string    :result_code
      t.string    :result_message
      t.boolean   :warning_notification_sent, default: false
    end
  end
end

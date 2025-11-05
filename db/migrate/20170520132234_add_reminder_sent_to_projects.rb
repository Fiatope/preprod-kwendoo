class AddReminderSentToProjects < ActiveRecord::Migration
  def change
    change_table :projects do |t|
      t.boolean :finishing_soon_reminder_sent
      t.boolean :still_inactive_reminder_sent
    end
  end
end

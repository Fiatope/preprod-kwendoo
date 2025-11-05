class ChangeNotificationDefaultLocaleToFr < ActiveRecord::Migration
  def up
    change_column_default :notifications, :locale, "fr"
  end
  def up
    change_column_default :notifications, :locale, "pt"
  end
end

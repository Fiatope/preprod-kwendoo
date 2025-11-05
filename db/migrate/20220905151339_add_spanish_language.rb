class AddSpanishLanguage < ActiveRecord::Migration[6.1]
  def change
    add_column :projects, :spanish, :text
    add_column :projects, :spanish_html, :text
  end
end

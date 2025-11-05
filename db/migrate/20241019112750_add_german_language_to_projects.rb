class AddGermanLanguageToProjects < ActiveRecord::Migration[6.1]
  def change
    add_column :projects, :german, :text
    add_column :projects, :german_html, :text
  end
end

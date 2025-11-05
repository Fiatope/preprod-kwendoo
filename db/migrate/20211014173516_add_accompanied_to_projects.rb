class AddAccompaniedToProjects < ActiveRecord::Migration[6.1]
  def change
    add_column :projects, :accompanied, :boolean, :default => false
  end
end

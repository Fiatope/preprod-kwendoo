class AddRequestFundsDateToProjects < ActiveRecord::Migration
  def change
    add_column :projects, :request_funds_date, :timestamp
  end
end

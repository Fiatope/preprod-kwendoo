class AddContributionToPaypluss < ActiveRecord::Migration
  def change
  	add_reference :payplus, :contribution, foreign_key: true
  end
end

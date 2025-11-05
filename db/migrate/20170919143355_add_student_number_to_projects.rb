class AddStudentNumberToProjects < ActiveRecord::Migration
  def change
    change_table :projects do |t|
      t.integer :student_number, index: true
    end
  end
end

class Reports::ContributionReportsForProjectOwnersController < Reports::BaseController
  before_action :check_if_project_belongs_to_user

  def end_of_association_chain
    reward_id  = params[:reward_id]
    conditions = if reward_id
      { reward_id: (reward_id == '0' ? nil : reward_id) }
    else
      {}
    end

    project = Project.find(params[:project_id])
    ContributionReportsForProjectOwner.new(project, conditions)
  end

  def index
    Spreadsheet.client_encoding = 'UTF-8'

    reward_id  = params[:reward_id]
    conditions = if reward_id
      { reward_id: (reward_id == '0' ? nil : reward_id) }
    else
      {}
    end
    project = Project.find(params[:project_id])
    c = ContributionReportsForProjectOwner.new(project, conditions)
    book = Spreadsheet::Workbook.new
    sheet1 = book.create_worksheet name: "Contributions report"
    if c.count > 0
      header = c.first.attributes.keys.map { |e| e.to_s.humanize }
      header.each_with_index {|e,i| sheet1[0,i] = e }
      c.each_with_index do |e, row_i|
        row = e.attributes.values
        row.each_with_index {|ee,i| sheet1[row_i+1,i] = ee }
      end
    end
    spreadsheet = StringIO.new 
    book.write spreadsheet 
    send_data spreadsheet.string, :filename => "#{project.name}_ContributionReport.xls", :type =>  "application/vnd.ms-excel"
  end

  def check_if_project_belongs_to_user
    redirect_to root_path unless policy(Project.find(params[:project_id])).update?
  end
end

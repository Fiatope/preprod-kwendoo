class Reports::BaseController < ApplicationController
  inherit_resources
  respond_to :csv
  respond_to :xls
  actions :index
end

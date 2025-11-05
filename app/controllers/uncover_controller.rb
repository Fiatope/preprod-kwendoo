class UncoverController < ApplicationController
  def index
    @presenter = UncoverPresenter.new(params)
  end
end

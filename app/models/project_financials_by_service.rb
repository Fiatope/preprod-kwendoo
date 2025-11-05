class ProjectFinancialsByService
  include Enumerable

  attr_accessor :project

  def initialize(project)
    @project = project
  end

  def each(&block)
    services.each do |service|
      block.call(service)
    end
  end

  def net_amount
   sum(&:net_amount)
  end

  def payment_service_fee
    sum(&:payment_service_fee)
  end

  def platform_fee
    if @project.accompanied?
      contributions.sum(:value) * Configuration[:platform_fee_percentage_cagnotte_accompagnee].to_f
    else
      if @project.currency == 'EUR'
        if contributions.sum(:value) <= 3000.to_f
          contributions.sum(:value) * Configuration[:platform_fee_percentage_eur_inferieure].to_f
        else
          contributions.sum(:value) * Configuration[:platform_fee_percentage_eur_superieure].to_f
        end
      elsif @project.currency == 'USD'
        contributions.sum(:value) * Configuration[:platform_fee_percentage_usd].to_f
      elsif @project.currency == 'CAD'
        contributions.sum(:value) * Configuration[:platform_fee_percentage_cad].to_f
      elsif @project.currency == 'GBP'
        contributions.sum(:value) * Configuration[:platform_fee_percentage_gbp].to_f
      else
        contributions.sum(:value) * Configuration[:platform_fee_percentage].to_f
      end
    end
  end

  def total_contributions
    sum(&:total_contributions)
  end

  private

  def services
    @services ||= Contribution.where(project: project).
      uniq.pluck(:payment_method).map do |service|
      ProjectFinancialByService.new(project, service)
    end
  end
end

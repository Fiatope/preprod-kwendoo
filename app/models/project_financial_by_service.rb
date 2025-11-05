class ProjectFinancialByService
  include Enumerable

  attr_accessor :project, :payment_service

  alias_method :payment_method, :payment_service

  def initialize(project, payment_service)
    @project, @payment_service = project, payment_service
  end

  def each(&block)
    contributions.each do |contribution|
      block.call(contribution)
    end
  end

  def net_amount
    contributions.to_a.sum(&:net_value) - platform_fee
  end

  def payment_service_fee
    contributions.sum(:value)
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
    contributions.length
  end

  private

  def contributions
    @contributions ||= project.contributions.with_state(:confirmed).
      where(payment_method: payment_service)
  end
end

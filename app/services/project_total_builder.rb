class ProjectTotalBuilder
  def initialize(project, payment_method=nil)
    @project = project
    @payment_method = payment_method
  end

  def attributes
    {
      net_amount:                          net_amount,      
      platform_fee:                        platform_fee,
      pledged:                             pledged,
      progress:                            progress,
      total_contributions:                 total_contributions,
      total_contributions_without_matches: total_contributions_without_matches,
      total_payment_service_fee:           total_payment_service_fee
    }
  end

  def perform
    ProjectTotal.find_or_create_by(project_id: @project.id).
    update(attributes)
  end

  private

  def contributions
    if @payment_method.present?
      @project.contributions.with_state(:confirmed, :refunded, :requested_refund).where("contributions.payment_method = ?", @payment_method)
    else
      @project.contributions.with_state(:confirmed, :refunded, :requested_refund)
    end
  end

  def net_amount
    # contributions.inject(0) { |sum, c| sum + c.net_value } - platform_fee - Configuration[:platform_fix_fee].to_f 
    contributions.inject(0) { |sum, c| sum + c.net_value } - platform_fee
  end

  def platform_fee
    if @project.accompanied?
      pledged * Configuration[:platform_fee_percentage_cagnotte_accompagnee].to_f
    else
      if @project.currency == 'EUR'
        if pledged <= 3000.to_f
          pledged * Configuration[:platform_fee_percentage_eur_inferieure].to_f
        else
          pledged * Configuration[:platform_fee_percentage_eur_superieure].to_f
        end
      elsif @project.currency == 'USD'
        pledged * Configuration[:platform_fee_percentage_usd].to_f
      elsif @project.currency == 'CAD'
        pledged * Configuration[:platform_fee_percentage_cad].to_f
      elsif @project.currency == 'GBP'
        pledged * Configuration[:platform_fee_percentage_gbp].to_f
      else
        pledged * Configuration[:platform_fee_percentage].to_f
      end
    end
  end

  def pledged
    contributions.sum(:value)
  end

  def progress
    if @project.goal.zero?
      0
    else
      (pledged / @project.goal * 100).to_i
    end
  end

  def total_contributions
    contributions.length
  end

  def total_contributions_without_matches
    contributions.where(matching_id: nil).length
  end

  def total_payment_service_fee
    contributions.inject(0) { |sum, c| sum + c.payment_service_fee }
  end
end

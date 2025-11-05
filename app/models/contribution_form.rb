class ContributionForm < Contribution
  validates_numericality_of :value, greater_than_or_equal_to: 1
  
  def currency_sym
    case currency
    when 'USD' then '$'
    when 'EUR' then '€'
    else '€'
    end
  end
end

class ThankYouMessagePolicy < ApplicationPolicy
  def create?
    record.project.total_contributions >= 2 && record.project.is_finalized?
  end

  def permitted_attributes
    { 
      thank_you_message: [
        :subject,
        :body
      ]
    }
  end

end

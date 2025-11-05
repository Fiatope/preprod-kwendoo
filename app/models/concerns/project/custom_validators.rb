module Project::CustomValidators
  extend ActiveSupport::Concern

  included do
    validate :permalink_cant_be_route
    validate :name_cant_be_numerical

    def name_cant_be_numerical
      errors.add(:name, I18n.t("activerecord.errors.models.project.attributes.name.cant_be_numerical")) if !!(name =~ /\A[-+]?[0-9]+\z/)
    end

    def self.permalink_on_routes?(permalink)
      permalink && self.get_routes.include?(permalink.downcase)
    end

    def permalink_cant_be_route
      errors.add(:permalink, I18n.t("activerecord.errors.models.project.attributes.permalink.invalid")) if Project.permalink_on_routes?(permalink)
    end
  end
end

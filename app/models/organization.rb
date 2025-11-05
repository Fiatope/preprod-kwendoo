class Organization < ActiveRecord::Base
  belongs_to :user
  mount_uploader :image,                 OrganizationUploader,         mount_on: :image
  mount_uploader :status,                OrganizationDocumentUploader, mount_on: :status
  mount_uploader :proof_of_registration, OrganizationDocumentUploader, mount_on: :proof_of_registration
end

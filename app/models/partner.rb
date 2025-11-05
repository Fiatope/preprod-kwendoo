# coding: utf-8
class Partner < ActiveRecord::Base
  extend  CatarseAutoHtml
  
  has_many   :projects, dependent: :destroy
  has_many   :users,    dependent: :destroy
  belongs_to :category

  mount_uploader :uploaded_image, ImageUploader,   mount_on: :uploaded_image
  mount_uploader :hero_image,     ProjectUploader, mount_on: :hero_image

  catarse_auto_html_for field: :about, video_width: 720, video_height: 405

  def featured_projects
    projects.without_state('canceled').where(featured: true)
  end

  def self.array
    self.all.collect { |c| [c.name, c.id] }
    # [['Choisir', '']].concat self.all.collect { |c| [c.name, c.id] }
      
    # [['Choisir', '']].concat order('name_'+ I18n.locale.to_s + ' ASC').collect { |c| [c.send('name_' + I18n.locale.to_s), c.id] }
  end

end

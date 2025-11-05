class Message  
  extend ActiveModel::Naming  
  include ActiveModel::Conversion    
  include ActiveModel::Validations
  include ActionView::Helpers::TextHelper

  attr_accessor :name, :email, :subject, :message, :type, :project_id
   
  validates :name,
            :presence => true
 
  validates :subject,
            :presence => true  

  validates :email,
            :format => { :with => /\b[A-Z0-9._%a-z\-]+@(?:[A-Z0-9a-z\-]+\.)+[A-Za-z]{2,4}\z/ }

  validates :message,
            :length => { :minimum => 4, :maximum => 1000 }

  def initialize(attributes = {})    
    attributes.each do |name, value|      
     send("#{name}=", value)    
    end  
  end    

  def deliver    
    return false unless valid?
    Pony.mail({
      :from => %("#{name}" <#{"contact@fiatope.com"}>),
      :reply_to => email,
      :subject => subject,
      :body => message,
      :html_body => simple_format(message)
    })
    
  end        

  def persisted?    
    false  
  end
end 


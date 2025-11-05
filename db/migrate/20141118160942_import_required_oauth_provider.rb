class ImportRequiredOauthProvider < ActiveRecord::Migration
  def change
    puts 'Creating OauthProvider entries...'
    categories = %w{twitter google_oauth2 linkedin}
    categories.each do |name|

      OauthProvider.find_or_create_by name: name do |provider|
        provider.path = name
        provider.secret = 'SOMETHING'
        provider.key = 'SOMETHING'
      end
    end

    # OauthProvider.find_or_create_by name: 'facebook' do |provider|
    #   provider.path = 'https://www.facebook.com/pages/Kwendoo/1556025521336892'
    #   provider.secret = 'b6422dfb350aae0dcbaa2a1f5a761d28'
    #   provider.key = '530650523772158'
    # end

    puts '---------------------------------------------'
    puts 'Done!'
  end
end

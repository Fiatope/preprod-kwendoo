namespace :reminders do

  desc "Sends an email to owners of projects finishing soon"
  task :projects_finishing_soon => :environment do
    Project.active.each do |project|
      next if project.finishing_soon_reminder_sent?
      next if (Time.now - project.online_date).to_f/(project.expires_at - project.online_date).to_f < 0.6666 
      
      project.update_column(:finishing_soon_reminder_sent, true)
      project.notify_owner(:project_finishing_soon)
    end
  end


  desc "Sends an email to owners of projects still inactive after 5 days"
  task :projects_still_inactive => :environment do
    # Run this task daily or the mail text (5 days elapsed) will be wrong
    Project.active.each do |project|
      next if project.contributions.count > 0
      next if project.still_inactive_reminder_sent?
      next if (Time.now - project.created_at).to_f/(project.expires_at - project.created_at).to_f > 0.333

      project.update_column(:still_inactive_reminder_sent, true)
      project.notify_owner(:project_still_inactive)
    end
  end

end

###
# Application's tasks.
# These task are required by the application.
# They are used on Heroku Scheduler.
###

desc 'This task is called by the Heroku cron add-on'
task :cron => :environment do
  Project.to_finish.each do |project|
    CampaignFinisherWorker.perform_async(project.id)
  end
end

desc 'This tasks should be executed 1x per day'
task notify_project_owner_about_new_confirmed_contributions: :environment do
  Project.with_contributions_confirmed_today.each do |project|
    Notification.notify_once(
      :project_owner_contribution_confirmed,
      project.user,
      {user_id: project.user.id, project_id: project.id, 'notifications.created_at' => Date.today},
      {project: project}
    )
  end
  Project.with_contributions_canceled_today.each do |project|
    Notification.notify_once(
      :project_owner_contribution_canceled,
      project.user,
      {user_id: project.user.id, project_id: project.id, 'notifications.created_at' => Date.today},
      {project: project}
    )
  end   
end

desc 'Move to deleted state all contributions that are in pending for one hour'
task :move_pending_contributions_to_trash => [:environment] do
  Contribution.where("state in('pending') and created_at + interval '1 hour' <  ?", Time.current).update_all({state: 'deleted'})
end

desc 'Cancel all waiting_confirmation contributions that is passed 4 weekdays'
task :cancel_expired_waiting_confirmation_contributions => :environment do
  Contribution.can_cancel.update_all(state: 'canceled')
end

desc 'Refund remaining amount from matches already finished'
task :complete_finished_matches => :environment do
  MatchFinisher.new.complete!
end

desc 'Activate new matches to start in the current day'
task :active_new_matches => :environment do
  MatchActivationWorker.perform_async
end

desc 'Check mangopay payouts already finished'
task :check_mangopay_payouts => :environment do
  payouts = Payout.where('status <> ?', 'SUCCEEDED')
  payouts.find_each do |payout|
      mangopay_payouts = MangoPay::PayOut.fetch(payout.mangopay_id)
      if mangopay_payouts['Status'] == 'SUCCEEDED'
          payout.status = 'SUCCEEDED'
          payout.result_code = mangopay_payouts['ResultCode']
          payout.result_message = mangopay_payouts['ResultMessage']
          payout.save
      end
  end
end

desc 'Check mangopay transactions already finished'
task :check_mangopay_transactions => :environment do
  if Configuration[:contribution_at]
    contributions = Contribution.where('payment_method = ? AND state = ? AND created_at >= ? AND payment_id IS NOT NULL', 'mangopay-creditcard', 'canceled', Configuration[:contribution_at])
    puts "======================= nbr contributions #{contributions.length.inspect} ====================================="
    puts "======================= contributions #{contributions.inspect} ====================================="
    contributions.find_each do |contribution|
        mangopay_transactions = MangoPay::Wallet.transactions(contribution.project.mangopay_wallet_handler.wallet_key)
        puts "======================= nbr mangopay_transactions #{mangopay_transactions.length.inspect} ====================================="
        puts "======================= mangopay_transactions #{mangopay_transactions.inspect} ====================================="
        mangopay_transactions.each do |mangopay_transaction|
            if mangopay_transaction['Id'] == contribution.payment_id && mangopay_transaction['Status'] == 'SUCCEEDED'
                contribution.confirm!
                contribution.notify_owner(:payment_confirmed,
                  {},
                  {
                    project: contribution.project,
                    bcc: Configuration[:email_payments]
                  }
                )
            end
        end
    end
  end
end

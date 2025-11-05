namespace :payouts do

  desc "Sends an email every day about failed payouts"
  task :retrieve_errors => :environment do
    
    payouts_with_error = []
    Payout.where("mangopay_id is not null").find_each do |payout|
      data = MangoPay::PayOut.fetch(payout.mangopay_id)
      if data["Status"] == "FAILED"
        payout.update_column(:status,          data["Status"])
        payout.update_column(:result_code,     data["ResultCode"])
        payout.update_column(:result_message,  data["ResultMessage"])
        if !payout.warning_notification_sent?
          payouts_with_error << payout
        end
      end
    end

    PayoutsMailer.prepare(payouts_with_error).deliver    
  end

end

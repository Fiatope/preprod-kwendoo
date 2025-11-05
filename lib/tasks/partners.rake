namespace :partners do

  desc "Resets all partner data and import all ensam data to create projects"
  task import_ensam: :environment do
    user = User.where(email: "ensam2018@mailinator.com").first_or_create!(
      password: "qwerty123",
      password_confirmation: "qwerty123"
    )
    user.confirm!
    user.update_attributes!(
      name: "Association des Élèves de l'École Nationale Supérieure d'Arts et Métiers",
      nickname: "AE ENSAM Châlons",
      bio: "Sal's! Cette année, nous innovons et te permettons de participer à cette acquisition si symbolique pour un futur Gadz’Arts: celle de son Zag",
      full_name: "Association des Élèves de l'École Nationale Supérieure d'Arts et Métiers de Châlons",
      phone_number: "0612345678",
      twitter_url: "https://twitter.com/ueam",
      facebook_url: "https://www.facebook.com/UnionElevesAM/",
      other_url: "https://www.ueam.org/",
      latitude: 48.9568046,
      longitude: 4.3583778,
      nationality: "FR",
      residence_country: "FR"
    )
    unless user.uploaded_image.present?
      user.remote_uploaded_image_url = "http://res.cloudinary.com/hbbskzktf/image/upload/v1505725367/PhotoProfil_btmfpx.jpg"
      user.save
    end

    partner = Partner.where(
      name: "Association des Élèves de l'École Nationale Supérieure d'Arts et Métiers",
      goal: 350,
      about: "Sal’s l’ancien ! Le p’tit est à la côte, alors y’a moy’s de faire péter la coher’s pour faire piner la fam’s !",
      headline: "Uniformes pour la remise des diplômes de l'ENSAM",
      currency: "EUR"
    ).first_or_create!
    
    user.update_column(:partner_id, partner.id)

    partner.update_attributes!(
      online_date: Date.new(2019,01,01),
      category_id: Category.first.id,
      latitude: 48.8336274,
      longitude: 2.3550516,
      primary_theme_color: "#142f57"
    )
    partner_data = [["1", "ALOUI", "Haithem"],
      ["2", "COUYBES", "Eugène"],
      ["3", "OUMANSKY", "Robin"],
      ["4", "ETIENNE", "Pierre-Louis"],
      ["5", "POUTOT", "Victorien"],
      ["6", "HAMADE", "Mohamed"],
      ["7", "RUIZ", "Alexis"],
      ["8", "BARRAZ", "Florian"],
      ["9", "CIROTTEAU", "Alban"],
      ["10", "BERTRAND", "Luc"],
      ["11", "CORDETTE", "Lilian"],
      ["12", "DOUZA", "Loco"],
      ["13", "BOUAUD", "Théodore"],
      ["14", "CARBON-GODIN", "Axel"],
      ["15", "HASANI", "Jurgen"],
      ["16", "BURGUIÈRES", "Louis"],
      ["17", "BRETON", "Sébastien"],
      ["18", "CHAINE", "Erwan"],
      ["19", "PHAM", "VAN Léo"],
      ["21", "VITRY", "Eloi"],
      ["22", "COIFFARD", "Tom"],
      ["23", "KHELIFA", "Mohamed Ameur"],
      ["24", "BENANE", "El Mehdi"],
      ["25", "NOEL", "Tom"],
      ["26", "PORTET", "Baptiste"],
      ["27", "RICHARD", "Alexis"],
      ["28", "CHARAF", "Chaimaa"],
      ["29", "MAJOUREL", "Thomas"],
      ["30", "DEMOULIN", "Quentin"],
      ["31", "TATIN", "Fabien"],
      ["32", "GOBY", "Thibault"],
      ["33", "MOREL", "Hugo"],
      ["34", "VANDERLEKEM", "Adam"],
      ["35", "CACHET", "Josselin"],
      ["36", "GUIHO", "Bastien"],
      ["37", "GUYOT", "Théo"],
      ["38", "BERNARD", "Tanguy"],
      ["39", "FAUQUEMBERGUE", "Laura"],
      ["40", "CHABROL", "Emma"],
      ["41", "ARZUR", "Milann"],
      ["42", "ROUDÈS", "Thomas"],
      ["43", "PATIN", "Matthieu"],
      ["44", "BOTTELLA", "Anthony"],
      ["45", "GRABZI", "Mohamed"],
      ["46", "KHALFI", "Adam"],
      ["47", "LE", "ROY Matthieu"],
      ["48", "PERNEL", "Gabriel"],
      ["49", "FROMENTIN", "Nicolas"],
      ["50", "DEMANGEAT", "Kieran"],
      ["51", "DESBAZEILLE", "Enguerrand"],
      ["52", "MOTTES", "Nicolas"],
      ["53", "HADJ-LARBI", "Ydir"],
      ["54", "FOUBERT", "Tom"],
      ["55", "GAUDIN", "Hélène"],
      ["56", "KLUSIEWICZ", "Cédric"],
      ["57", "KAIL", "Armand"],
      ["58", "FALOURD", "Anthony"],
      ["59", "CORMIER", "Théo"],
      ["60", "CLAIR", "Tewis"],
      ["61", "MORESTAIN", "Thibault"],
      ["62", "BONNEFON", "Elie"],
      ["63", "FEIJOEIRO", "Alexandre"],
      ["64", "BITAULD", "Andréa"],
      ["65", "APODE", "Joan"],
      ["66", "BARENNES", "Tristan"],
      ["67", "APRAHAMIAN", "Azad"],
      ["68", "ELGHANDOUR", "Nasrellah"],
      ["69", "GODEBOUT", "Tom"],
      ["70", "GIACALONE", "Lucila"],
      ["71", "KERMARREC", "Brendan"],
      ["72", "MICOL", "Gaspard"],
      ["73", "BÉLART", "Yohann"],
      ["74", "ALLOUCHE", "Alexandre"],
      ["75", "ANSCIEAU", "Olivier"],
      ["76", "BACHELLERIE", "Florian"],
      ["77", "BESSEAU", "Fanny"],
      ["78", "LAMDAHBIN", "Fatim Zahra"],
      ["79", "PROUST", "Jean-Baptiste"],
      ["80", "L'ANGE Capucine"],
      ["82", "POITTEVIN", "Gautier"],
      ["83", "CRANCÉE", "Rémi"],
      ["84", "SAOUDI", "Billel"],
      ["85", "CHAPTAL", "DE CHANTELOUP Xavier"],
      ["86", "GAIGNARD", "Alexandre"],
      ["87", "HUCHARD", "Lucas"],
      ["88", "DESCHAMPS", "Arnaud"],
      ["89", "MALOUCHE", "Neder"],
      ["90", "ROUYRRE", "Constant"],
      ["91", "CATAR", "Louis"],
      ["92", "PETIT", "Timothée"],
      ["93", "ALFONSI", "Enzo"],
      ["94", "BERJAOUI", "Akram"],
      ["95", "NASROUNE", "Moussa"],
      ["96", "DORYS-CHARNALET", "Clément"],
      ["97", "CRUZ", "BECERRA Nicolas"],
      ["98", "MANSUEL", "Quentin"],
      ["99", "JAOUEN-AIMÉ", "Lucas"],
      ["100", "PILLE", "Maxime"],
      ["101", "VIDAL", "Agathe"],
      ["102", "DAHO", "Riyad"],
      ["103", "DE", "LIVRON Jacques-Henri"],
      ["104", "MENDES", "Enzo"],
      ["106", "BOUATTOUR", "Amine"],
      ["107", "ROGER", "Benjamin"],
      ["108", "FÉRON", "Amélie"],
      ["109", "BESSE", "Solene"],
      ["110", "DESHAYES", "Guillaume"],
      ["111", "GUÉRIN", "Yann"],
      ["112", "BOURRHAYA", "Mourad"],
      ["113", "SAYED", "AHMAD Majd"],
      ["114", "BOURET", "Ferdinand"],
      ["115", "ROBERT", "Nicolas"],
      ["116", "OULDALI", "Merzak"],
      ["117", "OIKNINE", "Thomas"],
      ["118", "BOYET", "Eloïse"],
      ["119", "TELLIER", "Romain"],
      ["120", "VINCENT", "Corentin"],
      ["121", "HANOTEL", "Nicolas"],
      ["122", "DUVAL-VALENTIN", "Maxime"],
      ["123", "RANDRIAMA", "Nomena"],
      ["124", "CUZIN", "Mathis"],
      ["126", "ROUX-SICSIC", "Ludwig"],
      ["127", "ROBIN", "Jean"],
      ["128", "FÈVRE", "Léo"],
      ["129", "MONNIER", "Ewen"],
      ["130", "LANGLOIS-MEURINNE", "Paul"],
      ["131", "BOOMS", "Quentin"],
      ["133", "ROSA", "Bastien"],
      ["134", "XU", "Cécile"],
      ["135", "SOUKSAMLANE", "Cécile"],
      ["136", "BOISSEAU", "Baptiste"],
      ["137", "COUTURE", "Lucile"],
      ["138", "TARDY", "Étienne"],
      ["139", "NOVIANT", "Simon"],
      ["140", "CHABROL", "Guillaume"]
    ]
    ProjectTotal.where(project_id: partner.projects.pluck("id")).destroy_all
    partner.projects.destroy_all
    partner_data.map! {|e| e << partner.attributes }
    partner_data.each do |partner_data_point|
      project = partner.projects.where(
        name: generate_headline(partner_data_point)
      ).first_or_create!(
        user_id: user.id,
        student_number: partner_data_point[0],
        online_date: partner.online_date,
        online_days: (partner.online_date - Date.today),
        category_id: partner.category_id,
        goal: partner.goal,
        about: generate_about(partner_data_point),
        headline: generate_headline(partner_data_point),
        latitude: partner.latitude,
        longitude: partner.longitude,
        location: "ENSAM Châlons",
        permalink: "uniforme-#{partner_data_point[0].to_s.parameterize}-#{partner_data_point[1].parameterize}-#{partner_data_point[2].parameterize}",
        currency: partner.currency
      )
      project.remote_hero_image_url = "http://res.cloudinary.com/hbbskzktf/image/upload/v1505725361/PhotoPrincipale_z0laeq.jpg"
      project.remote_uploaded_image_url = "http://res.cloudinary.com/hbbskzktf/image/upload/v1505725361/PhotoPrincipale_z0laeq.jpg"
      project.save
    end
  end

  def generate_headline(partner_data_point)
    student_number      = partner_data_point[0]
    student_first_name  = partner_data_point[1]
    student_last_name   = partner_data_point[2]
    student_cursus_name = partner_data_point[3]
    partner_data_hash   = partner_data_point[4]
    "Uniforme de #{student_first_name} #{student_last_name} #{student_number}Ch218"
  end

  def generate_about(partner_data_point)
    student_number      = partner_data_point[0]
    student_first_name  = partner_data_point[1]
    student_last_name   = partner_data_point[2]
    student_cursus_name = partner_data_point[3]
    partner_data_hash   = partner_data_point[4]
    "Sal’s l’ancien ! Le p’tit est à la côte, alors y’a moy’s de faire péter la coher’s pour faire piner la fam’s !"
  end

end

# Il me faudrait la liste des numéros, noms, prénoms, (éventuellement programme/spécialité) de chaque étudiant,
# ainsi que logo, cover_picture, couleur principale & nom de l'association qui organise les cagnottes,
# texte type d'une cagnotte, photo de l'uniforme, prix de l'uniforme, date de deadline des cagnottes, date de la cérémonie de remise des diplômes

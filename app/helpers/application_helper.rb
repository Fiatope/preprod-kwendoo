module ApplicationHelper
  def default_meta_tags_fr
    {
      site: 'Kwendoo',
      title: 'Cagnotte en ligne gratuite et internationale',
      reverse: true,
      separator: '|',
      description: 'Cagnotte en ligne gratuite et internationale',
      keywords: 'Cagnotte mariage, Cagnotte naissance, Cagnotte baptême, Cagnotte anniversaire, Cagnotte en ligne, Cagnotte en ligne gratuite, Cagnotte en ligne internationale, Cagnotte pot de départ, Cagnotte association, Cadeau commun, Cagnotte EVJF, Cagnotte EVG, Cagnotte obsèques, Cagnotte environnement, Cagnotte entraide, Cagnotte en ligne sécurisé, Cagnotte santé',
      canonical: request.original_url,
      noindex: !Rails.env.production?,
      icon: [
        { href: image_url('favicon.ico') },
        { href: image_url('logo.png'), rel: 'apple-touch-icon', sizes: '180x180', type: 'image/jpg' },
      ],
      og: {
        site_name: 'Kwendoo',
        title: 'Cagnotte en ligne gratuite et internationale',
        description: 'Cagnotte en ligne gratuite et internationale', 
        type: 'website',
        url: request.original_url,
        image: image_url('logo.png')
      }
    }
  end

  def default_meta_tags_en
    {
      site: 'Kwendoo',
      title: 'International Online money pot',
      reverse: true,
      separator: '|',
      description: 'International Online money pot',
      keywords: 'Wedding pot, Birth pot, Baptism pot, Birthday pot, Online pot, Free online pot, International online pot, Starting pot pot, Association pot, Joint gift, EVJF pot, EVG pot, Funeral pot, Environment pot, Pot self-help, Secure online kitty, Health kitty',
      canonical: request.original_url,
      noindex: !Rails.env.production?,
      icon: [
        { href: image_url('favicon.ico') },
        { href: image_url('logo.png'), rel: 'apple-touch-icon', sizes: '180x180', type: 'image/jpg' },
      ],
      og: {
        site_name: 'Kwendoo',
        title: 'International Online money pot',
        description: 'International Online money pot', 
        type: 'website',
        url: request.original_url,
        image: image_url('logo.png')
      }
    }
  end
end
xml.instruct!

xml.urlset "xmlns" => "http://www.sitemaps.org/schemas/sitemap/0.9" do
  xml.url do
    xml.loc "http://www.kwendoo.com"
    xml.priority 1.0
    xml.changefreq "daily"
  end

  xml.url do
    xml.loc "http://www.kwendoo.com/tarifs"
    xml.priority 0.5
    xml.changefreq "weekly"
  end


  %w[apropos commentcamarche définition privacy guide-cagnotte-en-ligne labels cagnotte-pot-de-depart cagnotte-en-ligne-humanitaire cagnotte-en-ligne-association financement-participatif-en-afrique-le-jackpot-sous-certaines-conditions cagnotte-en-ligne-us-ca cagnotte-en-ligne-afrique conditions tarifs originekwendoo pourquoikwendoo exemples successful faq   ].each do |static|
    xml.url do
      xml.loc "http://www.kwendoo.com/#{static}"
      xml.priority 0.2
      xml.changefreq "monthly"
    end
  end
end

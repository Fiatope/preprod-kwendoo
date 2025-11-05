module HeroHeaderTagHelper
  def hero_header_tag(object, options = {}, image = nil, &block)
    # Useless condition for ENSAM image by default
    #if object.partner
    #  image = "http://res.cloudinary.com/hbbskzktf/image/upload/v1505832100/PhotoPrincipale_1_xqayyr.jpg"
    #  content_tag :header, capture(&block),
    #    class: [:hero, options[:class], image],
    #    data: { 'image-url' => "http://res.cloudinary.com/hbbskzktf/image/upload/v1505832100/PhotoPrincipale_1_xqayyr.jpg" }
    #else
      image ||= object.hero_image_url || '/assets/slides/BANNIERE-ACCEUIL.png'
      # image ||= object.partner.nil? ? '/assets/slides/BANNIERE-ACCEUIL.png' : object.partner.hero_image.url.nil? ? '/assets/slides/BANNIERE-ACCEUIL.png' : object.partner.hero_image.url
      content_tag :header, capture(&block),
        # class: [:hero, options[:class], image],
        class: [:hero, options[:class]],
        style: "background-image: linear-gradient(to bottom, rgba(255, 255, 255, 0), rgba(0, 0, 0, 0.6)), url(#{image}); background-repeat: no-repeat; background-position: center center; background-size: cover; min-height: 60dvh",
        data: { 'image-url' => image_url(image) }
    #end
  end
end

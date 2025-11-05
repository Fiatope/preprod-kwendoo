module Neighborly::Mangopay
  class Customer
    def initialize(user, request_params)
      @user = user
      @request_params = request_params
    end

    def fetch
      if !@user.mangopay_contributor.nil?
        @mangopay_contributor = ::RecursiveOpenStruct.new(@user.mangopay_contributor)
      else
        create!
      end
    end

    def update!
      if @user.mangopay_contributor.nil?
        create!
      else
        if @user.profile_type == "personal"
          begin
            @mangopay_contributor = ::MangoPay::NaturalUser.update(
             @user.mangopay_contributor.key,
             Email:              @user.email,
             FirstName:          @user.firstname,
             LastName:           @user.lastname,
             Birthday:           @user.birthday_to_timestamp,
             Nationality:        @user.nationality,
             CountryOfResidence: @user.residence_country,
             UserCategory: @user.projects.any? ? "OWNER" : "PAYER",
             TermsAndConditionsAccepted: true
            )
            puts "==================================================="
            puts "=====MANGOPAY NATURAL USER HAS BEEN UPDATED ======="
            puts "============== #{@mangopay_contributor} ==========="
            puts "==================================================="
            puts "==================================================="
          rescue MangoPay::ResponseError => ex
            puts "==================================================="
            puts "=========MANGOPAY UPDATE NATURAL USER HAS FAILED==="
            puts "============== SEE RESCUE FOR MORE INFO ==========="
            puts "==================================================="
            puts "==================================================="
            puts ex.details
          end
        elsif @user.profile_type == "organization"
          begin
            @mangopay_contributor = ::MangoPay::LegalUser.update(
              @user.mangopay_contributor_by_type.key,
              Name:                                   @user.organization.name,
              Email:                                  @user.email,
              LegalPersonType:                        'ORGANIZATION',
              LegalRepresentativeFirstName:           @user.firstname,
              LegalRepresentativeLastName:            @user.lastname,
              LegalRepresentativeBirthday:            @user.birthday_to_timestamp,
              LegalRepresentativeNationality:         @user.nationality,
              LegalRepresentativeCountryOfResidence:  @user.residence_country,
              LegalRepresentativeAdress:              @user.address,
              UserCategory: @user.projects.any? ? "OWNER" : "PAYER",
              TermsAndConditionsAccepted: true,
              HeadquartersAddress: @user.address
            )
          rescue MangoPay::ResponseError => ex
            puts "==================================================="
            puts "=========MANGOPAY LEGAL USER CREATION HAS FAILED==="
            puts "============== SEE RESCUE FOR MORE INFO ==========="
            puts "==================================================="
            puts "==================================================="
            puts ex.details
          end
        end
        # Documents upload
        if @user.official_document2_changed?
          if @user.kycs_updatable_elements.length < 0
            abort
            @user.kycs_updatable_elements.each do |kyc|
              kyc.update(uploaded_image: @user.official_document)
              kyc.update(uploaded_image: @user.official_document2)
            end
          else
            @loaded_doc = Array.new
            @loaded_doc << Kyc.create!(user: @user, uploaded_image: @user.official_document, proof_type: 'IDENTITY_PROOF')
            @loaded_doc << Kyc.create!(user: @user, uploaded_image: @user.official_document2, proof_type: 'IDENTITY_PROOF')
            @loaded_doc.each do |doc|
              documents = @user.mangopay_document(doc)
              documents.each do |mangopay_doc|
                doc.update!(document_key: mangopay_doc['Id'])
              end
            end
          end
        end
        if @user.organization && @user.organization.status_changed?
          if @user.kycs_articles_of_association_elements.length > 0
            @user.kycs_articles_of_association_elements.last.update(uploaded_image: @user.organization.status)
          else
            Kyc.create(user: @user, uploaded_image: @user.organization.status, proof_type: 'ARTICLES_OF_ASSOCIATION')
          end
        end
        if @user.organization && @user.organization.proof_of_registration_changed?
          if @user.kycs_kycs_registration_proof_elements_elements.length > 0
            @user.kycs_kycs_registration_proof_elements_elements.last.update(uploaded_image: @user.organization.proof_of_registration)
          else
            Kyc.create(user: @user, uploaded_image: @user.organization.proof_of_registration, proof_type: 'REGISTRATION_PROOF')
          end
        end
      end
    end

    def mangopay_user_url_type(mango_key)
      if @user.profile_type == "organization"
        ::MangoPay::LegalUser.url(mango_key)
      else
        ::MangoPay::NaturalUser.url(mango_key)
      end
    end

    private

    def create!
      if @user.profile_type == "personal"
        begin

            @mangopay_contributor = ::MangoPay::NaturalUser.create(
              Email:              @user.email,
              FirstName:          @user.firstname,
              LastName:           @user.lastname,
              Birthday:           @user.birthday_to_timestamp,
              Nationality:        @user.nationality,
              CountryOfResidence: @user.residence_country,
              UserCategory: "PAYER",
              TermsAndConditionsAccepted: true
            )
          @user.create_mangopay_contributor(key: @mangopay_contributor["Id"], href: mangopay_user_url_type(@mangopay_contributor["Id"]))
          puts "==================================================="
          puts "================MANGOPAY USER HAS BEEN CREATED ====================="
          puts "===============#{@mangopay_contributor}====================="
          puts "==================================================="
        rescue MangoPay::ResponseError => ex
          puts "==================================================="
          puts "================MANGOPAY USER CREATION HAS FAILED==="
          puts "===========FOR CLIENT ID => #{ENV['MANGOPAY_CLIENT_ID']} ==========="
          puts "=======AND MANGOPAY API KEY => #{ENV['MANGOPAY_CLIENT_PASSPHRASE']}="
          puts "==================================================="
          puts ex.details
        end
      elsif @user.profile_type == "organization"
        @mangopay_contributor = ::MangoPay::LegalUser.create(
          Name:                                   @user.organization.name,
          Email:                                  @user.email,
          LegalPersonType:                        'ORGANIZATION',
          LegalRepresentativeFirstName:           @user.firstname,
          LegalRepresentativeLastName:            @user.lastname,
          LegalRepresentativeBirthday:            @user.birthday_to_timestamp,
          LegalRepresentativeNationality:         @user.nationality,
          LegalRepresentativeCountryOfResidence:  @user.residence_country,
          LegalRepresentativeAdress:              @user.address,
          UserCategory: "PAYER",
          TermsAndConditionsAccepted: true,
          HeadquartersAddress: @user.address
        )
        @user.create_mangopay_organization_contributor(key: @mangopay_contributor.key, href: mangopay_user_url_type(@mangopay_contributor.key))
      else
        raise 'The user has no profile_type, contact the administrator please.'
      end
    end

    def user_params
      @request_params.permit(payment: [user: %i(
                                             name
                                             birthday
                                             nationality
                                             residence_country
                                             address_street
                                             address_city
                                             address_state
                                             address_zip_code
                                           )])[:payment][:user]
    end
  end
end

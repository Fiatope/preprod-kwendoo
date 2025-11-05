require 'sidekiq/web'

Neighborly::Application.routes.draw do
  get 'mailing_list/addUser'
  #get '/about', to: redirect('/learn')

  get '/culture', to: 'projects#culture'

  post :hooks,                  to: 'webhook/events#create'
  get 'webhooks/mangopay_hook', to: 'webhook/events#mangopay_hook'

  devise_for :users, path: '',
    path_names:  {
      sign_in:  :login,
      sign_out: :logout,
      sign_up:  :signup
    },
    controllers: {
      omniauth_callbacks: :omniauth_callbacks,
      sessions:           :sessions,
      registrations:      'registrations'
    }


  devise_scope :user do
    post '/signup', to: 'devise/registrations#create', as: :signup
  end

  get '/thank_you' => "static#thank_you"
  check_user_admin = lambda { |request| request.env["warden"].authenticate? and request.env['warden'].user.admin }

  # Mountable engines
  constraints check_user_admin do
    mount Sidekiq::Web => '/sidekiq'
  end

  # mount Neighborly::Api::Engine => '/api/', as: :neighborly_api
  # mount Neighborly::Dashboard::Engine => '/dashboard/', as: :neighborly_dashboard
  mount Neighborly::Mangopay::Creditcard::Engine => '/mangopay/creditcard/', as: :neighborly_mangopay_creditcard
  mount Neighborly::Mangopay::Engine => '/mangopay/', as: :neighborly_mangopay
  # mount Neighborly::Balanced::Creditcard::Engine => '/balanced/creditcard/', as: :neighborly_balanced_creditcard
  # mount Neighborly::Balanced::Bankaccount::Engine => '/balanced/bankaccount/', as: :neighborly_balanced_bankaccount
  # mount Neighborly::Balanced::Engine => '/balanced/', as: :neighborly_balanced

  # Blogo::Routes.mount_to(self, at: '/blog')

  # Non production routes
  if Rails.env.development?
    resources :emails, only: [ :index, :show ]
  end

  # Channels
  constraints ChannelConstraint do
    namespace :channels, path: '' do
      get '/', to: 'profiles#show', as: :profile
      resources :channels_subscribers, only: [:index, :create, :destroy]

      namespace :admin do
        get '/', to: 'dashboard#index', as: :dashboard

        namespace :reports do
          resources :subscriber_reports, only: [ :index ]
        end

        resources :followers, only: [ :index ]
        resources :projects, path: '/cagnottes', only: [ :index, :update] do
          member do
            put 'launch'
            put 'reject'
            put 'push_to_draft'
            put 'push_to_request_funds'
            put 'push_to_paid'
            put 'push_to_fraud_suspiscion' 
            put 'approve'
            put 'cancel'
          end
        end
      end

      resources :projects, path: '/cagnottes', only: [:new, :create]

      # NOTE We use index instead of create to subscribe comming back from auth via GET
      resource :channels_subscriber, path: '/cagnottes', only: [:show, :destroy], as: :subscriber
    end
  end

  mount Neighborly::Admin::Engine => '/admin/', as: :neighborly_admin

  # Root path should be after channel constraints
  root to: 'projects#index'

  # Static Pages
  get '/sitemap',                                to: 'static#sitemap',                     as: :sitemap
  get '/comment-ça-marche',                      to: 'static#how_it_works',                as: :how_it_works
  get '/faq',                                    to: 'static#faq',                         as: :faq
  get '/conditions',                             to: 'static#terms',                       as: :terms
  get '/privacy',                                to: 'static#privacy',                     as: :privacy
  get '/start',                                  to: 'projects#start',                     as: :start
  get '/tarifs',                                 to: 'static#price',                       as: :price
  get '/apropos',                                to: 'static#about',                       as: :about
  get '/apropos', to: redirect('/learn')
  get '/pourquoikwendoo',                        to: 'static#why_kwendoo',                 as: :why_kwendoo
  get '/ambassadeurs/hirondelle-de-l-avenir',                        to: 'static#hirondelle',                 as: :hirondelle
  get '/statistiques',                           to: 'discover#statistiques',              as: :statistiques
  get '/csr-partners',                           to: 'static#csr_partners',                as: :csr_partners
  get "/financement-participatif-en-afrique-le-jackpot-sous-certaines-conditions",                   to: "static#article_financement",                 as: :article_financement
  get '/org-partners',                           to: 'static#org_partners',                as: :org_partners
  get '/guide-cagnotte-en-ligne',                to: 'static#successful',                  as: :successful
  get '/jobs',                                   to: 'static#jobs',                        as: :jobs
  get '/labels',                                 to: 'static#labels',                      as: :labels
  get '/ambassadeurs',                           to: 'static#ambassadors',                 as: :ambassadors
  get '/nos-valeurs',                            to: 'static#values_ethics',               as: :values_ethics
  get '/originekwendoo',                         to: 'static#kwendoo_origin',              as: :kwendoo_origin
  get '/exemples-cagnottes',                     to: 'static#examples',                    as: :examples
  get '/définition',                             to: 'static#definition',                  as: :definition
  get '/cagnotte-pot-de-depart',                 to: 'static#potdedepart',                 as: :potdedepart
  get '/compte-entre-amis',                      to: 'static#compteentreamis',             as: :compteentreamis
  get '/cagnotte-baby-shower',                   to: 'static#cagnottebabyshower',          as: :cagnottebabyshower
  get '/cagnotte-en-ligne-humanitaire',          to: 'static#cagnottehumanitaire',         as: :cagnottehumanitaire
  get '/cagnotte-en-ligne-mariage',              to: 'static#cagnottemariage',             as: :cagnottemariage
  get '/cagnotte-en-ligne-noel',              to: 'static#cagnottenoel',             as: :cagnottenoel
  get '/cagnotte-en-ligne-amerique-latine',              to: 'static#cagnotteameriquelatine',             as: :cagnotteameriquelatine
  get '/cagnotte-en-ligne-suisse',              to: 'static#cagnottesuisse',             as: :cagnottesuisse
  get '/cagnotte-en-ligne-asie',              to: 'static#cagnotteasie',             as: :cagnotteasie
  get '/cagnotte-en-ligne-association',              to: 'static#cagnotteassociation',             as: :cagnotteassociation
  get '/cagnotte-en-ligne-anniversaire',         to: 'static#cagnotteannive',              as: :cagnotteannive  
  get '/Covid19',                                to: 'static#Covid19',                     as: :Covid19
  get '/cadeau-commun',                          to: 'static#cadeaucommun',                as: :cadeaucommun
  get '/cagnotte-en-ligne-soirees',              to: 'static#cagnottesoir',                as: :cagnottesoir
  get '/cagnotte-en-ligne-us-ca',                to: 'static#cagnotteetrangers',           as: :cagnotteetrangers
  get '/cagnotte-en-ligne-afrique',              to: 'static#cagnotteafrique',             as: :cagnotteafrique
  get '/pourquoi-choisir-une-cagnotte-en-ligne', to: 'static#pourquoi',                    as: :pourquoi
  get '',                            to: 'static#partenaires',                 as: :partenaires
  get '/googlef531541d3ba84380.html',            to: 'static#googlef531541d3ba84380.html', as: :googlef531541d3ba84380
  get '/la-presse-en-parle',                     to: 'static#presse',                      as: :presse 
  # get '/ou-vont-mes-dons',                       to: 'static#dons',                        as: :dons 
  get '/mail_all',                               to: 'static#mail_all',                    as: :mail_all
  post '/send_all_mails',                        to: 'static#send_all_mails',              as: :send_all_mails

  get '/top_cadeaux_originaux',                               to: 'static#top_cadeaux_originaux',                    as: :top_cadeaux_originaux
  get '/celebrations_uniques',                               to: 'static#celebrations_uniques',                    as: :celebrations_uniques
  get '/nouvelles_destinations_pour_cette_fin_dannee',                               to: 'static#nouvelles_destinations_pour_cette_fin_dannee',                    as: :nouvelles_destinations_pour_cette_fin_dannee
  get '/nouvel_an',                               to: 'static#nouvel_an',                    as: :nouvel_an



  # Only accessible on development
  if Rails.env.development?
    get '/base',                to: 'static#base',              as: :base
  end

  get '/cagnottes-publiques/(:state)(/near/:near)(/category/:category)(/tags/:tags)(/search/:search)', to: 'discover#index', as: :discover
  resources :tags, only: :index

  get '/crowdfunding/(:state)(/near/:near)(/category/:category)(/tags/:tags)(/search/:search)', to: 'uncover#index', as: :uncover
  resources :tags, only: :index

  get 'cards/:id/delete', to: 'neighborly/mangopay/creditcard/payments#delete'

  get '/admin/payouts', to: 'neighborly/admin/payouts#index'


  resources :projects, path: '/cagnottes'do
    member do
      put 'cancel', to: 'neighborly/admin/projects#cancel'
      put :show_project_on_homepage, to: 'neighborly/admin/projects#show_project_on_homepage' 
      put :remove_project_on_homepage, to: 'neighborly/admin/projects#remove_project_on_homepage' 
    end
  end

  resources :projects , path: '/projects'do
    member do
      put 'cancel', to: 'neighborly/admin/projects#cancel'
    end
  end

  namespace :reports do
    resources :contribution_reports_for_project_owners, only: :index
  end

  # Temporary
  get '/projects/neuse-river-greenway-benches-draft', to: redirect('/projects/neuse-river-greenway-benches')

  #customer message form
  resources :messages, only: [ :new, :create ] do
     get 'thank_you', on: :collection
  end
  #end

  #customer invitation to contribute form
  resources :invitations, only: [:new, :create] do
     get 'thank_you', on: :collection
  end

  get 'partenaires/ensam/uniformes',     to: 'projects#partner_index',      as: 'projects_partner_index'
  get 'partenaires/ensam/uniformes2018', to: 'projects#partner_index_2018', as: 'projects_partner_index_2018'


  post 'webhooks/orange-money-payment-confirmations', to: 'projects/contributions#orange_money_payment_confirmation'
  get  'webhooks/orange-money-payment-confirmations', to: 'projects/contributions#orange_money_payment_confirmation'

  post 'webhooks/pay-plus-africa-payment-confirmations', to: 'projects/contributions#pay_plus_africa_payment_confirmation'
  get  'webhooks/pay-plus-africa-payment-confirmations', to: 'projects/contributions#pay_plus_africa_payment_confirmation'

  post 'webhooks/airtel-africa-payment-confirmations', to: 'projects/contributions#airtel_africa_payment_confirmation'
  get  'webhooks/airtel-africa-payment-confirmations', to: 'projects/contributions#airtel_africa_payment_confirmation'


  resources :projects, path: '/cagnottes', except: :destroy do
    resources :faqs,               controller: 'projects/faqs',               only: [ :index, :create, :destroy ]
    resources :terms,              controller: 'projects/terms',              only: [ :index, :create, :destroy ]
    resources :updates,            controller: 'projects/updates',            only: [ :index, :create, :destroy ]
    resources :thank_you_messages, controller: 'projects/thank_you_messages', only: [ :index, :new, :create ]

    collection do
      get 'video'
      resources :build, controller: 'projects/build', as: 'project_build'
    end

    member do
      get 'embed'
      get 'video_embed'
      get 'embed_panel'
      get 'comments'
      get 'reports'
      get 'budget'
      get 'english'
      get 'spanish'
      get 'german'
      get 'success'
      get 'pay'
      get 'greeting_card'
      get 'presuccess'
      get 'mailing'
      post 'change_featured'
      post 'refund_all_contributions'
      post 'request_funds_by_user'
    end

    resources :rewards, except: :show do
      member do
        post 'sort'
      end
    end

    resources :contributions, controller: 'projects/contributions', except: :update do
      member do
        put 'credits_checkout'
        get 'orange_money_payment_initialization'
        get 'pay_plus_africa_payment_initialization'
        get 'airtel_africa_payment_initialization'
        get 'paypal_payment_return'
        get 'paypal_payment_cancel'
        get 'touch_payment_new'
        post 'touch_payment_initialization'
        post 'touch_payment_status'
        get 'touch_payment_return'
      end
    end

    resources :matches, controller: 'projects/matches', except: %i(index update destroy)
  end

  scope :login, controller: :sessions do
    devise_scope :user do
      get   :set_new_user_email
      patch :confirm_new_user_email
    end
  end

  resources :users do
    resources :questions,     controller: 'users/questions', only: [:new, :create]
    resources :projects,      path: '/cagnottes', controller: 'users/projects', only: :index
    resources :contributions, controller: 'users/contributions', only: :index do
      member do
        get :request_refund
        get :tax_receipt
      end
    end

    resources :authorizations, controller: 'users/authorizations', only: :destroy
    resources :unsubscribes,   only: :create
    member do
      get :settings
      get :credits
      get :payments
      get :mangopay_authentications
      get :edit
      post :delete_recursive
      put :update_email
      put :update_password
      put :update_bank_information
      put :mangopay_upload_kyc_files
    end
  end

  get :contact, to: 'contacts#new'
  resources :contacts, only: [:create]

  resources :images, only: [:new, :create]

  namespace :markdown do
    resources :previewer, only: :create
  end

  post '/subscribe_newsletter', to: 'users#subscribe_newsletter', as: 'subscribe_newsletter'

  # Redirect from old users url to the new
  get '/users/:id', to: redirect('neighbors/%{id}')

  # Temporary Routes
  get '/projects/57/video_embed', to: redirect('projects/ideagarden/video_embed')

  get '/set_email' => 'users#set_email', as: :set_email_users

  resources :partners, path: 'partenaires', only: [:new, :create, :edit, :update, :show] do
    collection do
      get :edit, to: 'partners#index', as: :edit_all
      get ':id/admin' => 'partners#admin'
    end
  end

  get '/smallbizz', to: 'partners#smallbizz'
  post '/adduser', to: 'mailing_list#addUser'
  put '/removeuser', to: 'mailing_list#removeUser'

  # get '/:id', to: redirect('projects/%{id}')
end

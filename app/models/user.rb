class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
    :recoverable, :rememberable, :validatable

  AVAILABLE_TOWNS = [
    "banoštor",
    "begeč",
    "beočin",
    "beočin selo",
    "bocke",
    "brankovac",
    "budisava",
    "bukovac",
    "bukovac/alibegovac",
    "čenej",
    "čerević",
    "čortanovci",
    "fruška gora",
    "futog",
    "irmovo",
    "kać",
    "kalište",
    "kisač",
    "kovilj",
    "ledinci",
    "lug",
    "nemanovci",
    "novi ledinci",
    "novi sad",
    "pejićevi salaši",
    "petrovaradin",
    "rakovac",
    "ribnjak",
    "rimski šančevi",
    "rumenka",
    "šangaj",
    "sremska kamenica",
    "sremski karlovci",
    "stari ledinci",
    "stepanovićevo",
    "susek",
    "temerin",
    "veternik"
  ].freeze

  paginates_per 50

  validates :streets, presence: true
  validates :towns, inclusion: {in: AVAILABLE_TOWNS}

  before_validation :downcase_towns

  scope :recent, -> { where("created_at > ?", 24.hours.ago) }

  def make_admin
    update!(admin: true)
  end

  def streets_array
    streets.split(",").map(&:strip)
  end

  def search_pending_articles
    streets_array
      .flat_map { Article.pending.where(town: towns).search_by_street(it) }
      .uniq
  end

  private

  def downcase_towns
    return if towns.blank?

    self.towns = towns.map(&:downcase).compact_blank
  end
end

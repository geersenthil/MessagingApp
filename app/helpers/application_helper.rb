module ApplicationHelper
  AVATAR_COLORS = %w[#6366f1 #0ea5e9 #10b981 #f59e0b #ef4444 #ec4899 #8b5cf6 #14b8a6].freeze

  # Colored circle with the user's initials, overlaid by their Gravatar if they have one
  # (d=blank makes Gravatar return a transparent image when there is none).
  def avatar(user, size: 36)
    color = AVATAR_COLORS[user.id.to_i % AVATAR_COLORS.size]
    hash = Digest::MD5.hexdigest(user.email.to_s.downcase)
    content_tag(:span, class: 'avatar', style: "--size: #{size}px; background: #{color}", title: user.fullname) do
      safe_join([
        user.initials,
        image_tag("https://www.gravatar.com/avatar/#{hash}?s=#{size * 2}&d=blank", alt: '', loading: 'lazy')
      ])
    end
  end

  def nav_link(label, path)
    link_to label, path, class: ['nav-link', ('active' if current_page?(path))]
  end
end

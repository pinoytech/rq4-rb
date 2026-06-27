# frozen_string_literal: true

module Rq4
  module Evaluator
    module_function

    def mode(input)
      mode = input.headers['sec-fetch-mode']
      dest = input.headers['sec-fetch-dest']
      signals = []

      return DimensionResult.new(code: '-', signals: []) if mode.nil? || mode.empty?

      if dest && !dest.empty?
        valid_dests = VALID_MODE_DEST[mode]
        signals << "mode_dest_invalid: #{mode}+#{dest}" if valid_dests && !valid_dests.include?(dest)
        signals << 'navigate_dest_empty' if mode == 'navigate' && dest == 'empty'
      end

      if mode == 'navigate' && input.method == 'POST' && dest == 'empty' &&
         !signals.include?('navigate_dest_empty')
        signals << 'navigate_post_dest_empty'
      end

      DimensionResult.new(code: signals.empty? ? 'v' : 'x', signals: signals)
    end

    def upgrade(input)
      mode = input.headers['sec-fetch-mode']
      uir = input.headers['upgrade-insecure-requests']
      fetch_user = input.headers['sec-fetch-user']
      signals = []

      return DimensionResult.new(code: '-', signals: []) if mode.nil? || mode.empty?

      is_navigation = mode == 'navigate'

      return DimensionResult.new(code: 'v', signals: []) if uir.nil? && fetch_user.nil?

      signals << "uir_on_#{mode}" if uir == '1' && !is_navigation
      signals << "fetch_user_on_#{mode}" if fetch_user == '?1' && !is_navigation

      DimensionResult.new(code: signals.empty? ? 'v' : 'x', signals: signals)
    end

    def identity(input)
      ua = input.headers['user-agent'] || ''
      sec_ch_ua = input.headers['sec-ch-ua']
      sec_ch_ua_platform = input.headers['sec-ch-ua-platform']
      sec_ch_ua_mobile = input.headers['sec-ch-ua-mobile']
      accept_lang = input.headers['accept-language']
      signals = []

      return DimensionResult.new(code: '-', signals: []) if sec_ch_ua.nil? && sec_ch_ua_platform.nil? && sec_ch_ua_mobile.nil?

      if sec_ch_ua
        ua_lower = ua.downcase
        signals << 'client_hints_with_firefox' if ua_lower.include?('firefox/') && !ua_lower.include?('chrome/')
        signals << 'client_hints_with_safari' if ua_lower.include?('safari/') && !ua_lower.include?('chrome/') && !ua_lower.include?('chromium/')
      end

      if sec_ch_ua_platform && !ua.empty?
        platform = sec_ch_ua_platform.delete('"').downcase
        ua_lower = ua.downcase
        signals << 'platform_windows_ua_mac' if platform == 'windows' && ua_lower.include?('macintosh')
        signals << 'platform_mac_ua_windows' if platform == 'macos' && ua_lower.include?('windows nt')
        signals << 'platform_linux_ua_desktop_other' if platform == 'linux' && (ua_lower.include?('windows nt') || ua_lower.include?('macintosh'))
      end

      if sec_ch_ua_mobile && !ua.empty?
        is_mobile_hint = sec_ch_ua_mobile == '?1'
        ua_lower = ua.downcase
        is_mobile_ua = ua_lower.include?('mobile') || ua_lower.include?('android')
        is_desktop_ua = (ua_lower.include?('windows nt') || ua_lower.include?('macintosh')) && !is_mobile_ua
        signals << 'mobile_hint_desktop_ua' if is_mobile_hint && is_desktop_ua
      end

      signals << 'full_client_hints_no_accept_language' if sec_ch_ua && sec_ch_ua_platform && sec_ch_ua_mobile && (accept_lang.nil? || accept_lang.empty?)

      DimensionResult.new(code: signals.empty? ? 'v' : 'x', signals: signals)
    end

    def transfer(input)
      mode = input.headers['sec-fetch-mode']
      site = input.headers['sec-fetch-site']
      content_type = input.headers['content-type']
      content_length = input.headers['content-length']
      accept = input.headers['accept'] || ''
      sec_ch_ua = input.headers['sec-ch-ua']
      signals = []

      if (mode.nil? || mode.empty?) && (content_type.nil? || content_type.empty?)
        return DimensionResult.new(code: '-',
                                   signals: [])
      end

      if content_type&.include?('application/x-www-form-urlencoded') &&
         content_length == '0' && site == 'none'
        signals << 'empty_form_urlencoded_site_none'
      end

      has_html_accept = accept.include?('text/html')
      signals << 'html_accept_on_cors' if has_html_accept && mode == 'cors'

      signals << 'html_accept_body_cors_chromium' if has_html_accept && input.has_body && sec_ch_ua && mode == 'cors'

      DimensionResult.new(code: signals.empty? ? 'v' : 'x', signals: signals)
    end
  end
end

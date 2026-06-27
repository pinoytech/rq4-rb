# frozen_string_literal: true

module Rq4
  VALID_MODE_DEST = {
    'navigate' => Set['document', 'iframe', 'frame', 'embed', 'object'].freeze,
    'same-origin' => Set['empty', 'font', 'image', 'script', 'style', 'video', 'audio', 'track',
                         'worker', 'sharedworker', 'manifest', 'report', 'xslt', 'json'].freeze,
    'cors' => Set['empty', 'font', 'image', 'script', 'style', 'video', 'audio', 'track',
                  'sharedworker', 'manifest', 'report', 'xslt', 'json'].freeze,
    'no-cors' => Set['empty', 'image', 'script', 'style', 'video', 'audio', 'track',
                     'report', 'object', 'embed'].freeze,
    'websocket' => Set['empty', 'websocket'].freeze
  }.freeze
end

# frozen_string_literal: true

# this template should not be published;
# this line shows a typical require line:
# require 'devrb-gem-template'
require_relative '../lib/devrb_gem_template'

log = Logger.instance

log.line('line1 line')
log.warn('line2 warn')
log.dbg('line3 dbg')

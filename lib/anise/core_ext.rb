# Optional core extensions, loaded with `require 'anise/core_ext'`. They
# let a reference and its namespace be written with a slash:
#
#   ann :foo/:doc, :text => "..."
#
# Without them, write it as a symbol or string: `ann :'foo/doc', ...`.

class Symbol
  #
  # Create new combination symbol with slash.
  #
  # @example
  #   :foo/:bar  #=> :'foo/bar'
  #
  def /(other)
    "#{self}/#{other}".to_sym
  end unless method_defined?(:/)
end

class String
  #
  # Create new combination string with slash.
  #
  # @example
  #   'foo'/'bar'  #=> 'foo/bar'
  #
  def /(other)
    "#{self}/#{other}"
  end unless method_defined?(:/)
end

# Copyright (c) 2006 Rubyworks. All rights reserved. (BSD-2-Clause License)

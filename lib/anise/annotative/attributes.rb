module Anise

  module Annotative

    # The {Annotative::Attributes} mixin modifies the attr_* methods to allow easy
    # addition of annotations for attributes. It modifies the built in
    # attribute methods (attr, attr_reader, attr_writer and attr_accessor),
    # and any other custom `attr_*` methods, to allow annotations to be
    # added to them directly rather than requiring a separate annotating
    # statement.
    #
    #   class X
    #     extend Anise::Annotative::Attributes
    #
    #     attr :a, :valid => lambda{ |x| x.is_a?(Integer) }
    #   end
    #
    # See {Annotation} module for more information.
    #
    # One thing to know: a `private` or `protected` line on its own does
    # not apply to the attributes that follow it. Ruby keeps that setting
    # for the class body alone, where a method that wraps `attr` can't see
    # it. Name the attributes instead:
    #
    #   class X
    #     extend Anise::Annotative::Attributes
    #
    #     attr :a, :doc => "one way"
    #     private :a
    #
    #     private attr(:b, :doc => "another")
    #   end
    #
    # @todo Currently annotated attributes alwasy use the standard
    #       annotator (:ann). In the future we might make this customizable.
    #
    module Attributes

      include Annotations

      #
      # When included into a class or module, {Annotation} is also
      # included and {Attribute::Aid} extends the class/module.
      #
      # @param base [Class, Module]
      #   The class or module to get features.
      #
      def self.extended(base)
        base_class = (class << base; self; end)
        attribute_methods(base).each do |attr_method|
          define_annotated_attribute(base_class, attr_method)
        end
      end

      #
      # The attribute methods of a class or module: all those whose names
      # start with `attr_`. A class can give its own list by defining an
      # `attribute_methods` class method before it is extended.
      #
      def self.attribute_methods(base)
        return base.attribute_methods if base.respond_to?(:attribute_methods)
        list  = base.public_methods(true)
        list += base.protected_methods(true)
        list += base.private_methods(true)
        list.select{ |m| m.to_s.start_with?('attr_') && m != :attr_callback }.uniq
      end

      #
      # Define an annotated attribute method, given an existing
      # non-annotated attribute method. The new method goes in a module
      # prepended to +base+, a singleton class, so that it can call the
      # existing one whether that is inherited or the class's own.
      #
      def self.define_annotated_attribute(base, attr_method_name)
        wrapper = Module.new do
          define_method(attr_method_name) do |*args|
            args.flatten!

            harg={}; while args.last.is_a?(Hash)
              harg.update(args.pop)
            end

            raise ArgumentError if args.empty? and harg.empty?

            if args.empty?  # hash mode
              harg.each { |a,h| __send__(attr_method_name,a,h) }
            else
              harg[:class] = args.pop if args.last.is_a?(Class)

              made = super(*args)

              args.each{|a| ann(a.to_sym,harg)}

              if harg.key?(:default) && DEFAULTING.include?(attr_method_name.to_sym)
                args.each{ |a| Attributes.define_default_reader(self, a.to_sym) }
              end

              instance_attributes!.concat(args)  #merge!

              # Use this callback to customize for your needs.
              if respond_to?(:attr_callback)
                attr_callback(self, args, harg)
              end

              # Return the names of the methods made, as Ruby's own attr
              # methods do, so that `private attr_accessor(...)` covers
              # the writers too. Failing that, the attributes' names.
              if Array === made && !made.empty? && made.all?{ |m| Symbol === m }
                return made
              else
                return args.map{ |a| a.to_sym }
              end
            end
          end
        end
        base.prepend(wrapper)
      end

      # The attribute methods whose readers honor a :default annotation.
      DEFAULTING = [:attr, :attr_reader, :attr_accessor]

      #
      # Redefine an attribute's reader to give its :default annotation
      # while the attribute has not been set. Once set, to anything, nil
      # included, the reader gives what was set.
      #
      # The default is looked up when it is first needed, so a subclass
      # can change it with `ann :name, :default=>value`. Each instance
      # gets its own copy (a +dup+), so a default such as `[]` is not
      # shared. A Proc is called instead, in the instance, and what it
      # returns is the default.
      #
      def self.define_default_reader(base, name)
        ivar = "@#{name}"
        hide = base.private_method_defined?(name) ? :private :
               base.protected_method_defined?(name) ? :protected : nil

        base.module_eval do
          remove_method(name) if method_defined?(name, false) || private_method_defined?(name, false)

          define_method(name) do
            unless instance_variable_defined?(ivar)
              from  = self.class.respond_to?(:ann) ? self.class : base
              value = from.ann(name, :default)
              value = Proc === value ? instance_exec(&value) : value.dup
              instance_variable_set(ivar, value)
            end
            instance_variable_get(ivar)
          end

          __send__(hide, name) if hide
        end
      end

      #
      # Instance attributes, including inherited attributes.
      #
      def instance_attributes
        a = []
        ancestors.each do |anc|
          next unless Attributes === anc
          if x = anc.instance_attributes!
            a |= x
          end
        end
        return a
      end

      #
      # Local instance attributes.
      #
      def instance_attributes!
        @instance_attributes ||= []
      end

      #
      # Return list of attributes that have a :class annotation.
      #
      #   class MyClass
      #     attr_accessor :test
      #     attr_accessor :name, String, :doc => 'Hello'
      #     attr_accessor :age, Integer
      #   end
      #
      #   MyClass.instance_attributes # => [:test, :name, :age]
      #   MyClass.classified_attributes # => [:name, :age]
      #
      def classified_attributes
        instance_attributes.find_all do |a|
          self.ann(a, :class)
        end
      end

      #
      # This adjusts #attr so that it can take annotations, and still
      # takes the old boolean argument for a writer.
      #
      def attr(*args)
        args.flatten!
        case args.last
        when TrueClass
          args.pop
          attr_accessor(*args)
        when FalseClass, NilClass
          args.pop
          attr_reader(*args)
        else
          attr_reader(*args)
        end
      end

    end

  end

end

# Copyright (c) 2006,2011 Thomas Sawyer. All rights reserved. (BSD-2-Clause License)

# Namespaces

Annotations are kept in namespaces. The standard namespace is `ann`.
Another is named after a slash in the reference.

    class N
      extend Anise::Annotations

      ann :a, :desc => "plain"
      ann 'a/cool', :desc => "Awesome!"
    end

The two do not mix.

    N.ann(:a, :desc).should == "plain"
    N.ann('a/cool', :desc).should == "Awesome!"

This is how to write an annotator of your own: a class method that adds
the namespace.

    class N
      def self.cool(ref, *keys)
        ann "#{ref}/cool", *keys
      end

      cool :b, :desc => "Very cool."
    end

    N.cool(:b, :desc).should == "Very cool."
    N.ann(:b).should == {}

## Slash Notation

Anise has an optional core extension that adds a `/` method to Symbol and
String, so that a reference and its namespace can be written as symbols.

    require 'anise/core_ext'

    N.ann(:a/:cool, :desc).should == "Awesome!"

It is not loaded by `require 'anise'`, since it changes core classes.

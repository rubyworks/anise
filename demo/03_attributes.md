# Annotative Attributes

Create a class that uses the `Annotative::Attributes` mixin.

    class X
      extend Anise::Annotative::Attributes

      attr :a, :count => 1
    end

Then we can see tht the attribute method `:a` has an annotation entry.

    X.ann(:a, :count).should == 1

## Default Values

The `:default` annotation is special. It is the value of the attribute
until the attribute is set.

    class D
      extend Anise::Annotative::Attributes

      attr_accessor :size, :default => 10
      attr_accessor :list, :default => []
    end

    d = D.new
    d.size.should == 10

    d.size = 3
    d.size.should == 3

Each object gets a copy of the default, so one object's list is not
another's.

    d.list << :a

    D.new.list.should == []

When the default is a Proc, it is called in the object, and what it
returns is used.

    class D
      attr_reader :area, :default => proc{ size * size }
    end

    D.new.area.should == 100

Being an annotation, a subclass can change it.

    class E < D
      ann :size, :default => 20
    end

    E.new.size.should == 20


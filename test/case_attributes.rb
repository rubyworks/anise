testcase Anise::Annotative::Attributes do

  context "attr" do

    test "takes annotations after the name" do
      c = Class.new do
        extend Anise::Annotative::Attributes
        attr :q
        attr :a, :x=>1
      end
      c.ann(:a).assert == {:x=>1}
      c.ann(:q).assert == {}
      c.new.assert.respond_to?(:a)
      c.new.assert.respond_to?(:q)
    end

    test "takes a class, which is the :class annotation" do
      c = Class.new do
        extend Anise::Annotative::Attributes
        attr :baz, Integer, :max=>10
      end
      c.ann(:baz).assert == {:max=>10, :class=>Integer}
    end

    test "still takes true for a writer" do
      c = Class.new do
        extend Anise::Annotative::Attributes
        attr :a, true
      end
      o = c.new
      o.a = 1
      o.a.assert == 1
    end

  end

  context "attr_accessor and the others" do

    test "take annotations too, and define the methods" do
      c = Class.new do
        extend Anise::Annotative::Attributes
        attr_accessor :x, :cast=>"to_s"
        attr_reader :r, :doc=>"read"
        attr_writer :w, :doc=>"write"
      end
      c.ann(:x, :cast).assert == "to_s"
      c.ann(:r, :doc).assert == "read"
      c.ann(:w, :doc).assert == "write"
      o = c.new
      o.x = 5
      o.x.assert == 5
      o.assert.respond_to?(:r)
      o.assert.respond_to?(:w=)
    end

    test "several attributes can share the annotations" do
      c = Class.new do
        extend Anise::Annotative::Attributes
        attr_accessor :a, :b, :doc=>"both"
      end
      c.ann(:a, :doc).assert == "both"
      c.ann(:b, :doc).assert == "both"
    end

    test "a hash of names gives each its own annotations" do
      c = Class.new do
        extend Anise::Annotative::Attributes
        attr_accessor :a=>{:doc=>"A"}, :b=>{:doc=>"B"}
      end
      c.ann(:a, :doc).assert == "A"
      c.ann(:b, :doc).assert == "B"
      c.new.assert.respond_to?(:b=)
    end

    test "with nothing to define it is an error" do
      c = Class.new{ extend Anise::Annotative::Attributes }
      ArgumentError.assert.raised?{ c.attr_accessor }
    end

  end

  context "instance_attributes" do

    test "lists the attributes defined" do
      c = Class.new do
        extend Anise::Annotative::Attributes
        attr_accessor :x, :cast=>"to_s"
        attr :y
      end
      c.instance_attributes.assert == [:x, :y]
    end

    test "includes those of a parent" do
      x = Class.new do
        extend Anise::Annotative::Attributes
        attr :a
      end
      y = Class.new(x){ attr :b }
      y.instance_attributes.sort.assert == [:a, :b]
      y.instance_attributes!.assert == [:b]
    end

    test "classified_attributes are those with a :class annotation" do
      c = Class.new do
        extend Anise::Annotative::Attributes
        attr_accessor :test
        attr_accessor :name, String, :doc=>'Hello'
        attr_accessor :age, Integer
      end
      c.classified_attributes.assert == [:name, :age]
    end

  end

  context "attr_callback" do

    test "is called with the class, the names and the annotations" do
      c = Class.new do
        def self.attr_callback(base, names, anns)
          (@seen ||= []) << [names, anns]
        end
        def self.seen; @seen; end
        extend Anise::Annotative::Attributes
        attr_reader :a, :doc=>"A"
      end
      c.seen.assert == [[[:a], {:doc=>"A"}]]
    end

  end

  context "a class's own attr_ methods" do

    test "are annotated as well" do
      c = Class.new do
        def self.attr_setting(*names)
          names.each{ |n| define_method(n){ :setting } }
        end
        extend Anise::Annotative::Attributes
        attr_setting :color, :doc=>"a setting"
      end
      c.ann(:color, :doc).assert == "a setting"
      c.new.color.assert == :setting
    end

  end

end

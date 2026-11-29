testcase Anise::Annotative::Variables do

  context "variable_annotator" do

    test "an instance variable annotates the next method defined" do
      c = Class.new do
        extend Anise::Annotative::Variables
        variable_annotator :@doc
        variable_annotator :@returns

        @doc     = "See what I mean?"
        @returns = NilClass

        def see; end
      end
      c.ann(:see, :@doc).assert == "See what I mean?"
      c.ann(:see, :@returns).assert == NilClass
    end

    test "it annotates only that method" do
      c = Class.new do
        extend Anise::Annotative::Variables
        variable_annotator :@doc
        @doc = "first"
        def a; end
        def b; end
        @doc = "third"
        def c; end
      end
      c.ann(:a).assert == {:@doc=>"first"}
      c.ann(:b).assert == {}
      c.ann(:c).assert == {:@doc=>"third"}
    end

    test "the variable is removed once used" do
      c = Class.new do
        extend Anise::Annotative::Variables
        variable_annotator :@doc
        @doc = "x"
        def a; end
      end
      c.instance_variable_defined?(:@doc).assert == false
    end

    test "the @ can be left off" do
      c = Class.new do
        extend Anise::Annotative::Variables
        variable_annotator :doc
        @doc = "x"
        def a; end
      end
      c.ann(:a, :@doc).assert == "x"
    end

    test "with a block, the block is called and nothing is annotated" do
      c = Class.new do
        extend Anise::Annotative::Variables
        def self.list
          @list ||= []
        end
        variable_annotator :@doc do |method, value|
          list << [method, value]
        end
        @doc = "See here!"
        def see; end
      end
      c.list.assert == [[:see, "See here!"]]
      c.ann(:see).assert == {}
    end

  end

  context "annotator" do

    test "takes a variable's name" do
      c = Class.new do
        extend Anise::Annotative::Variables
        annotator :@doc
        @doc = "x"
        def a; end
      end
      c.ann(:a, :@doc).assert == "x"
    end

    test "anything else is an error" do
      c = Class.new{ extend Anise::Annotative::Variables }
      ArgumentError.assert.raised?{ c.annotator(:doc) }
    end

  end

end

testcase "Anise modules used together" do

  test "method and attribute annotations in one class" do
    c = Class.new do
      extend Anise::Annotative::Methods
      extend Anise::Annotative::Attributes

      method_annotator :doc

      attr :x, :doc=>"still okay"

      doc "sure does"
      def y; end
    end
    c.ann(:x, :doc).assert == "still okay"
    c.ann(:y, :doc).assert == "sure does"
    c.instance_attributes.assert == [:x]
  end

  test "a method annotation applies to an annotated attribute" do
    c = Class.new do
      extend Anise::Annotative::Methods
      extend Anise::Annotative::Attributes
      method_annotator :req
      req 's', 't'
      attr :b, :doc=>"B"
    end
    c.ann(:b).assert == {:req=>['s', 't'], :doc=>"B"}
  end

  test "annotator picks methods or variables by the name" do
    c = Class.new do
      extend Anise::Annotative::Variables
      extend Anise::Annotative::Methods
      annotator :doc
      annotator :@note
      doc "d"
      @note = "n"
      def a; end
    end
    c.ann(:a).assert == {:@note=>"n", :doc=>"d"}
  end

end

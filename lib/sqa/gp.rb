# frozen_string_literal: true

#
# Genetic Programming for Trading Strategy Evolution
#
# This module implements a genetic algorithm to evolve trading strategy parameters.
# It optimizes indicator parameters (like RSI periods, MA lengths, etc.) to find
# profitable trading strategies through natural selection.
#
# Key Concepts:
# - Individual: A set of strategy parameters (chromosome)
# - Population: Collection of individuals
# - Fitness: Profitability measured by backtesting
# - Selection: Choosing best individuals to reproduce
# - Crossover: Combining parameters from two parent strategies
# - Mutation: Random parameter changes for diversity
#
# Example:
#   gp = SQA::GeneticProgram.new(
#     stock: stock,
#     population_size: 50,
#     generations: 100,
#     mutation_rate: 0.1
#   )
#
#   gp.define_genes(period: (5..30).to_a, buy_threshold: (20..40).to_a)
#   gp.fitness do |genes|
#     # Return a number, higher is better (e.g. a backtest's total_return)
#     # genes is e.g. { period: 14, buy_threshold: 30 }
#   end
#   best = gp.evolve   # => SQA::GeneticProgram::Individual (best.genes, best.fitness)
#

require 'forwardable'

module SQA
  class GeneticProgram
    # Represents an individual trading strategy with specific parameters
    class Individual
      attr_accessor :genes, :fitness

      def initialize(genes: {}, fitness: nil)
        @genes = genes.dup
        @fitness = fitness
      end

      def clone
        Individual.new(genes: @genes.dup, fitness: @fitness)
      end

      def to_s
        "Individual(fitness=#{fitness&.round(2)}, genes=#{genes})"
      end

      # Score this individual with +evaluator+ (a callable taking the genes
      # hash) unless it already has a fitness. A failing evaluation scores
      # -Infinity so the individual is bred out.
      def evaluate(evaluator)
        return if @fitness

        @fitness = evaluator.call(@genes)
      rescue => e
        @fitness = -Float::INFINITY
        puts "  Warning: Fitness evaluation failed for #{@genes}: #{e.message}"
      end
    end

    attr_reader :stock, :population, :best_individual, :generation, :history

    # Evolution hyperparameters, exposed through the accessors delegated below.
    Settings = Struct.new(:population_size, :generations, :mutation_rate, :crossover_rate, :elitism_count,
                          keyword_init: true)

    extend Forwardable

    def_delegators :@settings,
                   :population_size, :population_size=, :generations, :generations=,
                   :mutation_rate, :mutation_rate=, :crossover_rate, :crossover_rate=,
                   :elitism_count, :elitism_count=

    def initialize(stock:, population_size: 50, generations: 100, mutation_rate: 0.15, crossover_rate: 0.7, elitism_count: 2)
      @stock = stock
      @settings = Settings.new(population_size:, generations:, mutation_rate:, crossover_rate:, elitism_count:)

      @population = []
      @best_individual = nil
      @generation = 0
      @history = []
      @gene_constraints = {}
      @fitness_evaluator = nil
    end

    # Define the parameter space for evolution
    #
    # Example:
    #   gp.define_genes(
    #     indicator: [:rsi, :macd, :stoch],
    #     period: (5..30).to_a,
    #     buy_threshold: (20..40).to_a,
    #     sell_threshold: (60..80).to_a
    #   )
    def define_genes(**constraints)
      @gene_constraints = constraints
      self
    end

    # Define how to evaluate fitness for an individual
    #
    # The block receives an individual's genes hash and should return
    # a numeric fitness value (higher is better)
    #
    # Example:
    #   gp.fitness do |genes|
    #     backtest = SQA::Backtest.new(
    #       stock: stock,
    #       strategy: create_strategy_from_genes(genes),
    #       initial_capital: 10_000
    #     )
    #     results = backtest.run
    #     results.total_return # Higher return = higher fitness
    #   end
    def fitness(&block)
      @fitness_evaluator = block
      self
    end

    # Run the genetic algorithm evolution
    def evolve
      validate_evolve_prerequisites!

      initialize_population
      run_generations
      finish_evolution
    end

    private

    # Evolve the population for the configured number of generations.
    def run_generations
      generations.times do |gen|
        @generation = gen + 1
        run_generation
        @population = create_next_generation
      end
    end

    # Final evaluation of the last generation.
    # @return the best individual found
    def finish_evolution
      evaluate_population
      update_best_individual

      puts "\nEvolution complete!"
      puts "Best individual: #{@best_individual}"

      @best_individual
    end

    # Guard clause for evolve: ensure genes and fitness block are configured
    def validate_evolve_prerequisites!
      raise "Gene constraints not defined. Call define_genes first." if @gene_constraints.empty?
      raise "Fitness evaluator not defined. Call fitness with a block." unless @fitness_evaluator
    end

    # Evaluate the current population, track the best individual, and
    # record/print this generation's history entry.
    def run_generation
      evaluate_population
      current_best = update_best_individual

      entry = history_entry(current_best)
      @history << entry

      # Fitness is whatever the caller's block returns (a return fraction, a
      # Sharpe ratio, etc.) -- units are the caller's to know, so no "%" here.
      puts "Generation #{@generation}: Best=#{entry[:best_fitness].round(4)}, Avg=#{entry[:avg_fitness].round(4)}"
    end

    # This generation's history entry, given its best individual.
    def history_entry(current_best)
      {
        generation: @generation,
        best_fitness: current_best.fitness,
        avg_fitness: @population.sum(&:fitness) / @population.size.to_f,
        best_genes: current_best.genes.dup
      }
    end

    # Update @best_individual if the current population's best beats it.
    # @return the current population's best individual (not necessarily
    #   the same object as @best_individual)
    def update_best_individual
      current_best = @population.max_by(&:fitness)
      if @best_individual.nil? || current_best.fitness > @best_individual.fitness
        @best_individual = current_best.clone
      end

      current_best
    end

    # Initialize population with random individuals
    def initialize_population
      @population = Array.new(population_size) do
        Individual.new(genes: random_genes)
      end
    end

    # Generate random gene values within constraints
    def random_genes
      genes = {}
      @gene_constraints.each do |gene_name, possible_values|
        genes[gene_name] = Array(possible_values).sample
      end
      genes
    end

    # Evaluate fitness for all individuals in population
    def evaluate_population
      @population.each { |individual| individual.evaluate(@fitness_evaluator) }
    end

    # Create next generation through selection, crossover, and mutation
    def create_next_generation
      new_population = elites

      # Fill rest of population through crossover and mutation
      new_population.concat(breed_pair) while new_population.size < population_size

      new_population[0...population_size]
    end

    # Clones of the elitism_count fittest individuals (elitism).
    def elites
      @population.sort_by(&:fitness).reverse.first(elitism_count).map(&:clone)
    end

    # Two unevaluated children of two tournament-selected parents, crossed
    # over (at crossover_rate) and mutated (at mutation_rate).
    def breed_pair
      parent_1 = tournament_selection
      parent_2 = tournament_selection
      children = rand < crossover_rate ? crossover(parent_1, parent_2) : [parent_1.clone, parent_2.clone]

      children.each { |child| prepare_child(child) }
    end

    # Maybe mutate +child+, then clear its fitness so it is re-evaluated.
    def prepare_child(child)
      mutate(child) if rand < mutation_rate
      child.fitness = nil
    end

    # Tournament selection: pick best from random sample
    def tournament_selection(tournament_size: 3)
      tournament = @population.sample(tournament_size)
      tournament.max_by(&:fitness)
    end

    # Uniform crossover: combine genes from two parents
    # Each gene goes to child 1 from parent 1 (and child 2 from parent 2)
    # with probability 0.5, otherwise the other way round.
    def crossover(parent_1, parent_2)
      gene_names = @gene_constraints.keys
      from_first = gene_names.map { rand < 0.5 }

      [Individual.new(genes: inherit(gene_names, from_first, parent_1, parent_2)),
       Individual.new(genes: inherit(gene_names, from_first, parent_2, parent_1))]
    end

    # Genes taken from +preferred+ where +from_preferred+ is true, else from +other+.
    def inherit(gene_names, from_preferred, preferred, other)
      gene_names.each_with_index.to_h do |gene_name, idx|
        [gene_name, (from_preferred[idx] ? preferred : other).genes[gene_name]]
      end
    end

    # Mutation: randomly change some genes
    def mutate(individual)
      @gene_constraints.each do |gene_name, possible_values|
        if rand < 0.3 # 30% chance to mutate each gene
          individual.genes[gene_name] = Array(possible_values).sample
        end
      end
    end
  end
end

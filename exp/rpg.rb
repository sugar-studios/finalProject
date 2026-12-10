# rpg.rb - Turn-based RPG in the terminal
# Run with: ruby rpg.rb

# Shared by every character: taking damage and checking if still alive.
module Damageable
  def take_damage(amount)
    @health = [@health - amount, 0].max # HP can't go below 0
  end

  def alive?
    @health.positive?
  end
end

class Entity
  include Damageable

  attr_reader :name, :health, :max_health

  def initialize(name:, health:, attack_power:)
    @name = name
    @health = health
    @max_health = health
    @attack_power = attack_power
  end

  def attack(target)
    return unless alive? && target.alive? # the "is this action allowed?" check

    damage = rand(1..@attack_power)
    target.take_damage(damage)
    puts "#{name} attacks #{target.name} for #{damage} damage!"
  end
end

class Player < Entity
  def initialize(name: "Hero")
    super(name: name, health: 100, attack_power: 25)
  end

  def heal(amount)
    @health = [@health + amount, max_health].min # HP can't go above max
    puts "#{name} heals!"
  end
end

class Enemy < Entity
  def initialize(name:)
    super(name: name, health: 60, attack_power: 15)
  end
end

class Game
  def initialize
    @player = Player.new
    @enemies = [Enemy.new(name: "Goblin"), Enemy.new(name: "Skeleton"), Enemy.new(name: "Orc")]
  end

  def run
    @enemies.each do |enemy|
      puts "\nA #{enemy.name} appears!"
      battle(enemy)
      return if @quit

      unless @player.alive?
        puts "Game over!"
        return
      end
      puts "#{enemy.name} is defeated!"
    end
    puts "Victory!"
  end

  private

  def battle(enemy)
    while @player.alive? && enemy.alive?
      puts "\n#{@player.name}: #{@player.health}/#{@player.max_health} HP | " \
           "#{enemy.name}: #{enemy.health}/#{enemy.max_health} HP"
      puts "1) Attack  2) Heal"
      print "> "

      input = gets
      return exit_game if input.nil? # end of input (Ctrl-D)

      case input.chomp
      when "1" then @player.attack(enemy)
      when "2" then @player.heal(15)
      else
        puts "Invalid option"
        next # enemy does not get a turn
      end

      enemy.attack(@player)
    end
  end

  def exit_game
    puts "\nExiting game."
    @quit = true
  end
end

# Start the game only when this file is run directly,
# so a test file can load the classes without starting a game.
Game.new.run if __FILE__ == $PROGRAM_NAME

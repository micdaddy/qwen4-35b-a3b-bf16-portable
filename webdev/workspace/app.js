/* workspace/app.js - Interactive Model Selector & Playground */
/* ~60 lines, no external CDNs */

document.addEventListener('DOMContentLoaded', () => {
  const models = [
    { id: 'qwen3.5-9b', name: 'Qwen3.5-9B', desc: 'Fast 9B parameter model for quick responses', defaultPrompt: 'Explain quantum computing in simple terms.' },
    { id: 'gemma-4-e4b', name: 'Gemma-4-E4B', desc: '4B parameter model optimized for efficiency', defaultPrompt: 'Write a short poem about AI.' },
    { id: 'qwen4-35b', name: 'Qwen4-35B', desc: 'Powerful 35B model for complex reasoning', defaultPrompt: 'Analyze this code snippet and suggest improvements.' }
  ];

  const cards = document.querySelectorAll('.model-card');
  const promptInput = document.querySelector('.prompt-input');
  const outputArea = document.querySelector('.output-area');

  // Model selector click handlers
  cards.forEach(card => {
    card.addEventListener('click', () => {
      const model = models.find(m => m.id === card.dataset.modelId);
      if (model) {
        promptInput.value = model.defaultPrompt;
        updateOutput('selected', `Switched to ${model.name}`);
        promptInput.focus();
      }
    });
  });

  // Playground submit handler
  const submitBtn = document.querySelector('.submit-btn');
  if (submitBtn) {
    submitBtn.addEventListener('click', () => {
      const model = models.find(m => m.id === card.dataset.modelId);
      if (model) {
        runSimulation(model, promptInput.value);
      }
    });
  }

  // Enter key handler
  promptInput.addEventListener('keypress', (e) => {
    if (e.key === 'Enter' && submitBtn) {
      const model = models.find(m => m.id === card.dataset.modelId);
      if (model) {
        runSimulation(model, promptInput.value);
      }
    }
  });

  // Initialize with first model
  if (cards.length > 0) {
    const firstModel = models[0];
    promptInput.value = firstModel.defaultPrompt;
    updateOutput('success', `Ready: ${firstModel.name} selected`);
  }
});

function runSimulation(model, prompt) {
  const outputArea = document.querySelector('.output-area');
  outputArea.className = 'output-area loading';
  outputArea.textContent = 'Processing request with ' + model.name + '...\n\n';

  setTimeout(() => {
    const responses = [
      'Response from ' + model.name + ':\n\n' + formatResponse(model, prompt),
      'Response from ' + model.name + ':\n\n' + formatResponse(model, prompt)
    ];
    const response = responses[Math.floor(Math.random() * responses.length)];
    
    outputArea.className = 'output-area success';
    outputArea.textContent = response;
  }, 1500);
}

function formatResponse(model, prompt) {
  const responses = {
    'qwen3.5-9b': 'Quantum computing uses quantum bits (qubits) that can exist in superposition, allowing parallel computation of multiple states simultaneously. Unlike classical bits (0 or 1), qubits can be both 0 and 1 at the same time, enabling exponential speedup for specific problems like factoring large numbers or simulating quantum systems.',
    'gemma-4-e4b': 'AI is the simulation of human intelligence in machines. Imagine a digital brain that learns from data, recognizes patterns, and generates creative solutions—like a helpful assistant that never sleeps, always eager to learn something new!',
    'qwen4-35b': 'Here are key improvements:\n\n1. Add error handling for edge cases\n2. Include input validation\n3. Consider asynchronous processing\n4. Add logging for debugging\n5. Optimize memory usage\n\nThese changes will make the code more robust and production-ready.'
  };
  return responses[model.id] || `Response from ${model.name}:\n\nGreat question! The 'AI Workstation Hub' is your local AI playground. Try different models and prompts to explore capabilities.';
}

function updateOutput(type, text) {
  const outputArea = document.querySelector('.output-area');
  if (outputArea) {
    outputArea.className = `output-area ${type}`;
    outputArea.textContent = text;
  }
}

// Console helper for debugging
console.log('AI Workstation Hub initialized. Select a model and try the playground!');
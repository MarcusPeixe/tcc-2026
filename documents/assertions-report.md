# Tests

- class `TestQMLSampler`
  - method `test_exact_mode_probabilities_and_dyadic_counts`
    - **assertEqual** (`self.assertEqual(counts, {'0': 1, '1': 1})`)
    - **assertTrue** (`self.assertTrue(res.metadata.get('exact', False))`)
    - **assertIsNone** (`self.assertIsNone(res.metadata.get('shots', None))`)
  - method `test_exact_mode_ignores_shots_override`
  - method `test_exact_mode_join_data_matches_statevector_probabilities`
  - method `test_input_output_parameter_sweep_shape`
    - **assertEqual** (`self.assertEqual(res.data.shape, (2,))`)
    - **assertEqual** (`self.assertEqual(res.data.c.shape, (2,))`)
  - method `test_sampling_mode_delegates_to_statevector_sampler`
    - **assertEqual** (`self.assertEqual(rq, rr)`)
- class `TestQMLEstimator`
  - method `test_exact_mode_is_deterministic_and_ignores_precision`
    - **assertTrue** (`self.assertTrue(r0.metadata.get('exact', False))`)
    - **assertEqual** (`self.assertEqual(r0.metadata.get('target_precision'), 0.0)`)
  - method `test_delegate_mode_matches_statevector_estimator`
  - method `test_input_output_formats`
    - **assertTrue** (`self.assertTrue(res.metadata.get('exact', False))`)
- class `TestSamplerGradient`
  - method `test_single_circuit`
  - method `test_gradient_p`
  - method `test_gradient_u`
  - method `test_gradient_efficient_su2`
  - method `test_gradient_2qubit_gate`
  - method `test_gradient_parameter_coefficient`
  - method `test_gradient_parameters`
  - method `test_gradient_multi_arguments`
  - method `test_gradient_validation`
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_spsa_gradient`
    - **assertRaises** (`self.assertRaises(ValueError)`)
- class `TestSamplerGradientRuntime`
  - method `test_gradient_validation`
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
- class `TestQGT`
  - method `test_qgt_derivative_type`
  - method `test_qgt_phase_fix`
  - method `test_qgt_coefficients`
  - method `test_qgt_parameters`
  - method `test_qgt_multi_arguments`
  - method `test_qgt_validation`
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_precision`
    - **assertEqual** (`self.assertEqual(result.precision, 0.1)`)
    - **assertEqual** (`self.assertEqual(precision, None)`)
    - **assertEqual** (`self.assertEqual(result.precision, 0.2)`)
    - **assertEqual** (`self.assertEqual(precision, 0.2)`)
    - **assertEqual** (`self.assertEqual(result.precision, 0.1)`)
    - **assertEqual** (`self.assertEqual(precision, 0.1)`)
    - **assertEqual** (`self.assertEqual(result.precision, 0.3)`)
    - **assertEqual** (`self.assertEqual(precision, 0.2)`)
  - method `test_operations_preserved`
    - **assertTrue** (`self.assertTrue(all(('initialize' in ops_i[0].keys() for ops_i in ops)))`)
  - method `test_transpiler`
    - **assertGreater** (`self.assertGreater(counts[0], 0)`)
- class `TestEstimatorGradient`
  - method `test_gradient_operators`
    - **assertAlmostEqual** (`self.assertAlmostEqual(value[0], correct_result, 3)`)
    - **assertAlmostEqual** (`self.assertAlmostEqual(value[0], correct_result, 3)`)
  - method `test_single_circuit_observable`
    - **assertAlmostEqual** (`self.assertAlmostEqual(value[0], correct_result, 3)`)
  - method `test_gradient_p`
    - **assertAlmostEqual** (`self.assertAlmostEqual(value, correct_results[i][j], 3)`)
  - method `test_gradient_u`
    - **assertAlmostEqual** (`self.assertAlmostEqual(value, correct_results[i][j], 3)`)
  - method `test_gradient_efficient_su2`
  - method `test_gradient_2qubit_gate`
  - method `test_gradient_parameter_coefficient`
  - method `test_gradient_parameters`
  - method `test_gradient_multi_arguments`
  - method `test_gradient_validation`
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_spsa_gradient`
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_operations_preserved`
    - **assertTrue** (`self.assertTrue(all(('initialize' in ops_i[0].keys() for ops_i in ops)))`)
    - **assertAlmostEqual** (`self.assertAlmostEqual(result.gradients[0].item(), expect, places=5)`)
- class `TestEstimatorGradientRuntime`
  - method `test_gradient_operators`
    - **assertAlmostEqual** (`self.assertAlmostEqual(value[0], correct_result, 1)`)
    - **assertAlmostEqual** (`self.assertAlmostEqual(value[0], correct_result, 1)`)
  - method `test_single_circuit_observable`
    - **assertAlmostEqual** (`self.assertAlmostEqual(value[0], correct_result, 1)`)
  - method `test_gradient_p`
    - **assertAlmostEqual** (`self.assertAlmostEqual(value, correct_results[i][j], 1)`)
  - method `test_gradient_u`
    - **assertAlmostEqual** (`self.assertAlmostEqual(value, correct_results[i][j], 1)`)
  - method `test_gradient_efficient_su2`
  - method `test_gradient_2qubit_gate`
  - method `test_gradient_parameter_coefficient`
  - method `test_gradient_parameters`
  - method `test_gradient_multi_arguments`
  - method `test_gradient_validation`
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_operations_preserved`
    - **assertTrue** (`self.assertTrue(all(('initialize' in ops_i[0].keys() for ops_i in ops)))`)
    - **assertAlmostEqual** (`self.assertAlmostEqual(result.gradients[0].item(), expect, places=5)`)
- class `TestQFI`
  - method `test_qfi`
  - method `test_qfi_phase_fix`
  - method `test_qfi_maxcut`
  - method `test_precision`
    - **assertEqual** (`self.assertEqual(result.precision, 0.1)`)
    - **assertEqual** (`self.assertEqual(precision, None)`)
    - **assertEqual** (`self.assertEqual(result.precision, 0.2)`)
    - **assertEqual** (`self.assertEqual(precision, 0.2)`)
    - **assertEqual** (`self.assertEqual(result.precision, 0.1)`)
    - **assertEqual** (`self.assertEqual(precision, 0.1)`)
    - **assertEqual** (`self.assertEqual(result.precision, 0.3)`)
    - **assertEqual** (`self.assertEqual(precision, 0.2)`)
- class `TestOptimizers`
  - method `test_adam`
  - method `test_cg`
  - method `test_gradient_descent`
  - method `test_cobyla`
  - method `test_l_bfgs_b`
  - method `test_p_bfgs`
  - method `test_nelder_mead`
  - method `test_powell`
  - method `test_slsqp`
  - method `test_spsa`
  - method `test_tnc`
  - method `test_gsls`
    - **assertLessEqual** (`self.assertLessEqual(x_value, 0.01)`)
    - **assertLessEqual** (`self.assertLessEqual(n_evals, 10000)`)
    - **assertLessEqual** (`self.assertLessEqual(res.fun, 0.01)`)
    - **assertLessEqual** (`self.assertLessEqual(res.nfev, 10000)`)
  - method `test_scipy_optimizer`
  - method `test_scipy_optimizer_callback`
    - **assertTrue** (`self.assertTrue(values)`)
  - method `test_scipy_optimizer_parse_bounds`
    - **assertFalse** (`self.assertFalse('bounds' in optimizer._options)`)
    - **assertFalse** (`self.assertFalse('bounds' in optimizer._kwargs)`)
  - method `test_nlopt`
- class `TestOptimizerSerialization`
  - method `test_scipy`
    - **assertEqual** (`self.assertEqual(from_dict._method, method.lower())`)
    - **assertEqual** (`self.assertEqual(from_dict._options, options)`)
  - method `test_independent_reconstruction`
    - **assertEqual** (`self.assertEqual(from_dict.settings['maxiter'], 1)`)
    - **assertEqual** (`self.assertEqual(from_dict.settings['options'], {'tea': 'with milk'})`)
    - **assertEqual** (`self.assertEqual(from_dict.settings['coffee'], 'without sugar')`)
    - **assertNotEqual** (`self.assertNotEqual(id(serialized['options']), id(from_dict.settings['options']))`)
  - method `test_adam`
    - **assertEqual** (`self.assertEqual(settings['maxiter'], 100)`)
    - **assertTrue** (`self.assertTrue(settings['amsgrad'])`)
  - method `test_aqgd`
    - **assertListEqual** (`self.assertListEqual(settings['maxiter'], [200, 100])`)
    - **assertListEqual** (`self.assertListEqual(settings['eta'], [0.2, 0.1])`)
    - **assertListEqual** (`self.assertListEqual(settings['momentum'], [0.25, 0.1])`)
  - method `test_gradient_descent`
    - **assertEqual** (`self.assertEqual(settings['maxiter'], 10)`)
    - **assertEqual** (`self.assertEqual(settings['learning_rate'], 0.01)`)
  - method `test_gsls`
    - **assertEqual** (`self.assertEqual(settings['maxiter'], 100)`)
    - **assertEqual** (`self.assertEqual(settings['sampling_radius'], 0.001)`)
  - method `test_spsa`
    - **assertDictEqual** (`self.assertDictEqual(spsa.settings, options)`)
  - method `test_spsa_custom_iterators`
    - **assertTrue** (`self.assertTrue(np.allclose(settings['learning_rate'], expected_learning_rate))`)
    - **assertTrue** (`self.assertTrue(np.allclose(settings['perturbation'], expected_perturbation))`)
  - method `test_qnspsa`
    - **assertDictEqual** (`self.assertDictEqual(settings, expected)`)
    - **assertDictEqual** (`self.assertDictEqual(reconstructed.settings, expected)`)
- class `TestNLoptOptimizer`
  - method `test_optimizer_support`
    - **assertIn** (`self.assertIn('gradient', support_levels)`)
    - **assertIn** (`self.assertIn('bounds', support_levels)`)
    - **assertIn** (`self.assertIn('initial_point', support_levels)`)
  - method `test_optimizer_settings`
    - **assertEqual** (`self.assertEqual(settings['max_evals'], self.max_evals)`)
  - method `test_minimize_simple_quadratic`
    - **assertTrue** (`self.assertTrue(np.allclose(result.x, np.array([4.0, 4.0]), atol=0.01))`)
  - method `test_minimize_rosenbrock`
    - **assertLess** (`self.assertLess(result.fun, 0.0001)`)
    - **assertLess** (`self.assertLess(result.nfev, self.max_evals)`)
  - method `test_minimize_with_invalid_bounds`
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_minimize_with_clamped_initial_point`
    - **assertTrue** (`self.assertTrue(np.allclose(result.x, np.array([5.0, 0.0]), atol=0.01))`)
- class `TestOptimizerAQGD`
  - method `test_raises_exception`
    - **assertRaises** (`self.assertRaises(AlgorithmError, AQGD, maxiter=[1000], eta=[1.0, 0.5], momentum=[0.0, 0.5])`)
  - method `test_max_grouped_evals_non_parallelizable`
    - **assertAlmostEqual** (`self.assertAlmostEqual(sum(np.round(x_new / max(x_new), 7)), 0)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
- class `TestOptimizerADAM`
  - method `test_optimizer_minimize`
    - **assertAlmostEqual** (`self.assertAlmostEqual(result.fun, 0.0, places=6)`)
    - **assertTrue** (`self.assertTrue(np.allclose(result.x, np.zeros_like(self.initial_point), atol=0.01))`)
  - method `test_optimizer_with_noise`
    - **assertAlmostEqual** (`self.assertAlmostEqual(result.fun, 0.0, places=4)`)
    - **assertTrue** (`self.assertTrue(np.allclose(result.x, np.zeros_like(self.initial_point), atol=0.01))`)
  - method `test_amsgrad`
    - **assertAlmostEqual** (`self.assertAlmostEqual(result.fun, 0.0, places=6)`)
    - **assertTrue** (`self.assertTrue(np.allclose(result.x, np.zeros_like(self.initial_point), atol=0.01))`)
  - method `test_save_load_params`
    - **assertTrue** (`self.assertTrue(np.allclose(adam._m, new_adam._m))`)
    - **assertTrue** (`self.assertTrue(np.allclose(adam._v, new_adam._v))`)
    - **assertEqual** (`self.assertEqual(adam._t, new_adam._t)`)
  - method `test_settings`
    - **assertEqual** (`self.assertEqual(settings['maxiter'], 100)`)
    - **assertEqual** (`self.assertEqual(settings['tol'], 1e-06)`)
    - **assertEqual** (`self.assertEqual(settings['lr'], 0.1)`)
    - **assertEqual** (`self.assertEqual(settings['beta_1'], 0.9)`)
    - **assertEqual** (`self.assertEqual(settings['beta_2'], 0.99)`)
    - **assertEqual** (`self.assertEqual(settings['noise_factor'], 1e-08)`)
    - **assertEqual** (`self.assertEqual(settings['eps'], 1e-10)`)
    - **assertEqual** (`self.assertEqual(settings['amsgrad'], False)`)
    - **assertEqual** (`self.assertEqual(settings['snapshot_dir'], None)`)
  - method `test_callback`
    - **assertTrue** (`self.assertTrue(all((isinstance(value, expected_types[i]) for value in values)))`)
    - **assertEqual** (`self.assertEqual(len(history[key]), 100)`)
- class `TestGSLS`
  - method `test_minimize_rosenbrock`
    - **assertIsInstance** (`self.assertIsInstance(result, OptimizerResult)`)
    - **assertLess** (`self.assertLess(result.fun, 1.0)`)
    - **assertLess** (`self.assertLess(result.nfev, 2000)`)
  - method `test_minimize_bounds`
    - **assertIsInstance** (`self.assertIsInstance(result, OptimizerResult)`)
    - **assertTrue** (`self.assertTrue(np.all(result.x >= -0.05) and np.all(result.x <= 0.05))`)
  - method `test_settings`
    - **assertEqual** (`self.assertEqual(settings['maxiter'], 200)`)
    - **assertEqual** (`self.assertEqual(settings['sampling_radius'], 0.1)`)
    - **assertEqual** (`self.assertEqual(settings['initial_step_size'], 0.01)`)
  - method `test_sample_set`
    - **assertEqual** (`self.assertEqual(directions.shape, (num_points, n))`)
    - **assertEqual** (`self.assertEqual(points.shape, (num_points, n))`)
    - **assertTrue** (`self.assertTrue(np.all(points >= var_lb) and np.all(points <= var_ub))`)
- class `TestUMDA`
  - method `test_get_set`
    - **assertTrue** (`self.assertTrue(umda.disp)`)
    - **assertEqual** (`self.assertEqual(umda.size_gen, 30)`)
    - **assertEqual** (`self.assertEqual(umda.alpha, 0.6)`)
    - **assertEqual** (`self.assertEqual(umda.maxiter, 100)`)
  - method `test_settings`
    - **assertEqual** (`self.assertEqual(umda.settings, set_)`)
  - method `test_minimize`
    - **assertIsNotNone** (`self.assertIsNotNone(res.fun)`)
    - **assertEqual** (`self.assertEqual(len(res.x), len(x_0))`)
  - method `test_callback`
    - **assertEqual** (`self.assertEqual(len(nfevs), 1)`)
    - **assertIsInstance** (`self.assertIsInstance(nfevs[0], int)`)
    - **assertEqual** (`self.assertEqual(len(parameters), 1)`)
    - **assertIsInstance** (`self.assertIsInstance(parameters[0], np.ndarray)`)
    - **assertEqual** (`self.assertEqual(parameters[0].size, 5)`)
    - **assertEqual** (`self.assertEqual(len(fvals), 1)`)
    - **assertIsInstance** (`self.assertIsInstance(fvals[0], float)`)
- class `TestSPSA`
  - method `test_pauli_two_design`
    - **assertLess** (`self.assertLess(result.fun, -0.95)`)
    - **assertEqual** (`self.assertEqual(result.nfev, expected_nfev)`)
  - method `test_recalibrate_at_optimize`
    - **assertIsNone** (`self.assertIsNone(spsa.learning_rate)`)
    - **assertIsNone** (`self.assertIsNone(spsa.perturbation)`)
  - method `test_learning_rate_perturbation_as_iterators`
    - **assertAlmostEqual** (`self.assertAlmostEqual(np.linalg.norm(result.x), 2, places=2)`)
  - method `test_learning_rate_perturbation_as_arrays`
    - **assertAlmostEqual** (`self.assertAlmostEqual(np.linalg.norm(result.x), 2, places=2)`)
  - method `test_termination_checker`
    - **assertLess** (`self.assertLess(result.nit, maxiter)`)
  - method `test_callback`
    - **assertTrue** (`self.assertTrue(all((isinstance(value, expected_types[i]) for value in values)))`)
    - **assertEqual** (`self.assertEqual(len(history[key]), maxiter)`)
  - method `test_estimate_stddev`
    - **assertAlmostEqual** (`self.assertAlmostEqual(result, 0)`)
  - method `test_qnspsa_fidelity_primitives`
    - **assertAlmostEqual** (`self.assertAlmostEqual(result[0], 1)`)
  - method `test_qnspsa_max_evals_grouped`
    - **assertAlmostEqual** (`self.assertAlmostEqual(result.fun[0], 0.473, places=3)`)
    - **assertEqual** (`self.assertEqual(result.nfev, expected_nfev)`)
  - method `test_point_sample`
    - **assertEqual** (`self.assertEqual(result.nfev, expected_nfev)`)
- class `TestGradientDescent`
  - method `test_pauli_two_design`
    - **assertLess** (`self.assertLess(result.fun, -0.95)`)
    - **assertEqual** (`self.assertEqual(result.nfev, 1300)`)
  - method `test_callback`
    - **assertEqual** (`self.assertEqual(len(history), 1)`)
    - **assertIsInstance** (`self.assertIsInstance(history[0][0], int)`)
    - **assertIsInstance** (`self.assertIsInstance(history[0][1], np.ndarray)`)
    - **assertIsInstance** (`self.assertIsInstance(history[0][2], float)`)
    - **assertIsInstance** (`self.assertIsInstance(history[0][3], float)`)
  - method `test_minimize`
    - **assertLess** (`self.assertLess(result.fun, 1e-05)`)
  - method `test_no_start`
    - **assertRaises** (`self.assertRaises(AttributeError)`)
  - method `test_start`
    - **assertIsNone** (`self.assertIsNone(optimizer.state)`)
    - **assertIsNone** (`self.assertIsNone(optimizer.perturbation)`)
    - **assertEqual** (`self.assertEqual(test_state, optimizer.state)`)
  - method `test_ask`
    - **assertIsNone** (`self.assertIsNone(ask_data.x_fun)`)
  - method `test_evaluate`
  - method `test_tell`
  - method `test_continue_condition`
    - **assertTrue** (`self.assertTrue(optimizer.continue_condition())`)
    - **assertFalse** (`self.assertFalse(optimizer.continue_condition())`)
    - **assertFalse** (`self.assertFalse(optimizer.continue_condition())`)
  - method `test_step`
  - method `test_wrong_dimension_gradient`
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
- class `TestNFTOptimizer`
  - method `test_optimizer_support`
    - **assertIn** (`self.assertIn('gradient', support_levels)`)
    - **assertIn** (`self.assertIn('bounds', support_levels)`)
    - **assertIn** (`self.assertIn('initial_point', support_levels)`)
  - method `test_minimize_simple_quadratic`
    - **assertTrue** (`self.assertTrue(np.allclose(result.x, np.array([3.0, 3.0]), atol=0.01))`)
  - method `test_optimizer_settings`
    - **assertEqual** (`self.assertEqual(settings['maxiter'], 400)`)
    - **assertEqual** (`self.assertEqual(settings['maxfev'], 1000)`)
- class `TestLearningRate`
  - method `test_learning_rate`
    - **assertEqual** (`self.assertEqual(constant_learning_rate_input, next(constant_learning_rate))`)
    - **assertEqual** (`self.assertEqual(list_learning_rate_input[i], next(list_learning_rate))`)
    - **assertEqual** (`self.assertEqual(list_learning_rate_input[i], next(generator_learning_rate))`)
- class `TestComputeUncompute`
  - method `test_1param_pair`
  - method `test_1param_pair_local`
  - method `test_local`
  - method `test_4param_pairs`
  - method `test_symmetry`
  - method `test_no_params`
  - method `test_left_param`
  - method `test_right_param`
  - method `test_not_set_circuits`
    - **assertRaises** (`self.assertRaises(TypeError)`)
  - method `test_circuit_mismatch`
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_asymmetric_params`
  - method `test_input_format`
  - method `test_input_measurements`
- class `TestFidelityQuantumKernel`
  - method `test_svc_callable`
    - **assertEqual** (`self.assertEqual(score, 1.0)`)
  - method `test_svc_precomputed`
    - **assertEqual** (`self.assertEqual(score, 1.0)`)
  - method `test_defaults`
    - **assertGreaterEqual** (`self.assertGreaterEqual(score, 0.5)`)
  - method `test_max_circuits_per_job`
  - method `test_exceptions`
    - **assertRaises** (`self.assertRaises(ValueError, msg="Unsupported value of 'evaluate_duplicates'.")`)
    - **assertRaises** (`self.assertRaises(ValueError, msg="Unsupported value of 'max_circuits_per_job'.")`)
  - method `test_evaluate_symmetric`
  - method `test_evaluate_asymmetric`
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_enforce_psd`
    - **assertFalse** (`self.assertFalse(np.all(np.greater_equal(eigen_values, -1e-10)))`)
    - **assertTrue** (`self.assertTrue(np.all(np.greater_equal(eigen_values, -1e-10)))`)
  - method `test_validate_input`
    - **assertRaises** (`self.assertRaises(ValueError, kernel.evaluate, x_vec)`)
    - **assertRaises** (`self.assertRaises(ValueError, kernel.evaluate, x_vec)`)
    - **assertRaises** (`self.assertRaises(ValueError, kernel.evaluate, x_vec)`)
    - **assertRaises** (`self.assertRaises(ValueError, kernel.evaluate, x_vec)`)
    - **assertRaises** (`self.assertRaises(ValueError, kernel.evaluate, x_vec, y_vec)`)
    - **assertRaises** (`self.assertRaises(ValueError, kernel.evaluate, x_vec, y_vec)`)
    - **assertRaises** (`self.assertRaises(ValueError, kernel.evaluate, x_vec, y_vec)`)
  - method `test_properties`
    - **assertEqual** (`self.assertEqual(qc, kernel.feature_map)`)
    - **assertEqual** (`self.assertEqual(fidelity, kernel.fidelity)`)
    - **assertEqual** (`self.assertEqual(False, kernel.enforce_psd)`)
    - **assertEqual** (`self.assertEqual('none', kernel.evaluate_duplicates)`)
    - **assertEqual** (`self.assertEqual(1, kernel.num_features)`)
- class `TestDuplicates`
  - method `test_evaluate_duplicates`
    - **assertEqual** (`self.assertEqual(self.circuit_counts, expected_num_circuits)`)
  - method `test_evaluate_duplicates_asymmetric`
    - **assertEqual** (`self.assertEqual(self.circuit_counts, expected_num_circuits)`)
- class `TestStatevectorKernel`
  - method `test_svc_callable`
    - **assertEqual** (`self.assertEqual(score, 1.0)`)
  - method `test_svc_precomputed`
    - **assertEqual** (`self.assertEqual(score, 1.0)`)
  - method `test_defaults`
    - **assertGreaterEqual** (`self.assertGreaterEqual(score, 0.5)`)
  - method `test_with_shot_noise`
  - method `test_enforce_psd`
    - **assertFalse** (`self.assertFalse(np.all(np.greater_equal(w, -1e-10)))`)
    - **assertTrue** (`self.assertTrue(np.all(np.greater_equal(w, -1e-10)))`)
  - method `test_aer_statevector`
    - **assertGreaterEqual** (`self.assertGreaterEqual(score, 0.5)`)
  - method `test_statevector_cache`
    - **assertEqual** (`self.assertEqual(kernel._get_statevector.cache_info().currsize, len(self.sample_train))`)
    - **assertEqual** (`self.assertEqual(kernel._get_statevector.cache_info().currsize, len(self.sample_train) + len(self.sample_test))`)
    - **assertEqual** (`self.assertEqual(kernel._get_statevector.cache_info().currsize, 3)`)
    - **assertEqual** (`self.assertEqual(kernel._get_statevector.cache_info().currsize, 0)`)
  - method `test_evaluate_symmetric`
  - method `test_evaluate_asymmetric`
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_validate_input`
    - **assertRaises** (`self.assertRaises(ValueError, kernel.evaluate, x_vec)`)
    - **assertRaises** (`self.assertRaises(ValueError, kernel.evaluate, x_vec)`)
    - **assertEqual** (`self.assertEqual(kernel.feature_map.num_qubits, 3)`)
    - **assertRaises** (`self.assertRaises(ValueError, kernel.evaluate, x_vec)`)
    - **assertRaises** (`self.assertRaises(ValueError, kernel.evaluate, x_vec, y_vec)`)
    - **assertRaises** (`self.assertRaises(ValueError, kernel.evaluate, x_vec, y_vec)`)
    - **assertRaises** (`self.assertRaises(ValueError, kernel.evaluate, x_vec, y_vec)`)
  - method `test_properties`
    - **assertEqual** (`self.assertEqual(qc, kernel.feature_map)`)
    - **assertEqual** (`self.assertEqual(1, kernel.num_features)`)
  - method `test_pickling`
    - **assertEqual** (`self.assertEqual(type(kernel1), type(kernel2))`)
    - **assertEqual** (`self.assertEqual(type(kernel1), type(kernel3))`)
    - **assertNotEqual** (`self.assertNotEqual(kernel1, kernel2)`)
    - **assertNotEqual** (`self.assertNotEqual(kernel1, kernel3)`)
    - **assertEqual** (`self.assertEqual(type(kernel1._get_statevector), type(kernel2._get_statevector))`)
    - **assertEqual** (`self.assertEqual(type(kernel1._get_statevector), type(kernel3._get_statevector))`)
    - **assertEqual** (`self.assertEqual(kernel1._get_statevector, None)`)
    - **assertEqual** (`self.assertEqual(kernel2._get_statevector, None)`)
    - **assertEqual** (`self.assertEqual(kernel3._get_statevector, None)`)
    - **assertEqual** (`self.assertEqual(kernel1.__dict__, kernel2.__dict__)`)
    - **assertEqual** (`self.assertEqual(kernel1.__dict__, kernel3.__dict__)`)
- class `TestStatevectorKernelDuplicates`
  - method `test_with_duplicates`
    - **assertEqual** (`self.assertEqual(self.computation_counts, expected_computations)`)
  - method `test_with_duplicates_asymmetric`
    - **assertEqual** (`self.assertEqual(self.computation_counts, expected_computations)`)
- class `TestPrimitivesTrainableQuantumKernelClassify`
  - method `test_training_parameters`
    - **assertEqual** (`self.assertEqual(kernel._training_parameters, self.training_parameters)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_evaluate_symmetric`
  - method `test_evaluate_asymmetric`
  - method `test_incomplete_binding`
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError)`)
  - method `test_properties`
    - **assertEqual** (`self.assertEqual(len(self.training_parameters), kernel.num_training_parameters)`)
    - **assertEqual** (`self.assertEqual(self.num_features, kernel.num_features)`)
  - method `test_default_feature_map`
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError)`)
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError)`)
- class `TestQuantumKernelTrainer`
  - method `test_default_fit`
  - method `test_fit_with_params`
    - **assertTrue** (`self.assertTrue(np.all(qkt_result.quantum_kernel.parameter_values))`)
  - method `test_fit_with_no_params`
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_asymmetric_trainable_parameters`
- class `TestSamplerQNN`
  - method `test_sampler_qnn`
  - method `test_sampler_qnn_gradient`
    - **assertAlmostEqual** (`self.assertAlmostEqual(float(np.max(np.abs(diff))), 0.0, places=3)`)
    - **assertAlmostEqual** (`self.assertAlmostEqual(float(np.max(np.abs(diff))), 0.0, places=3)`)
  - method `test_setters_getters`
    - **assertEqual** (`self.assertEqual(sampler_qnn.input_params, [params[0]])`)
    - **assertEqual** (`self.assertEqual(sampler_qnn.weight_params, [params[1]])`)
    - **assertFalse** (`self.assertFalse(sampler_qnn.input_gradients)`)
    - **assertTrue** (`self.assertTrue(sampler_qnn.input_gradients)`)
  - method `test_no_parameters`
  - method `test_qnn_qc_circuit_construction`
    - **assertEqual** (`self.assertEqual(sampler_qnn_qc.input_params, sampler_qc.input_params)`)
    - **assertEqual** (`self.assertEqual(sampler_qnn_qc.weight_params, sampler_qc.weight_params)`)
  - method `test_postprocess_with_transpiled_layout`
    - **assertGreaterEqual** (`self.assertGreaterEqual(max(physical_positions), num_logical, msg=f'Test requires qubits at high positions to trigger the bug. Got positions {physical_positions}, but max must be >= {num_logical}.')`)
    - **assertGreaterEqual** (`self.assertGreaterEqual(2 ** max(physical_positions), threshold, msg=f'2^{max(physical_positions)} = {2 ** max(physical_positions)} should be >= threshold {threshold} to trigger the bug.')`)
    - **assertEqual** (`self.assertEqual(qnn.num_virtual_qubits, num_logical, msg='QNN should see 2 logical qubits, not 8 physical.')`)
    - **assertEqual** (`self.assertEqual(result.shape[1], 2 ** num_logical, msg='Output dimension should match logical qubits, not physical qubits.')`)
    - **assertAlmostEqual** (`self.assertAlmostEqual(prob_sum, 1.0, places=1, msg=f'Probabilities sum to {prob_sum:.4f} but should be ~1.0. If significantly less, measurements are being discarded instead of marginalized.')`)
- class `TestNeuralNetwork`
  - method `test_forward_shape`
    - **assertEqual** (`self.assertEqual(shape, (batch_size, *network.output_shape))`)
  - method `test_backward_shape`
    - **assertEqual** (`self.assertEqual(input_grad.shape, (batch_size, *network.output_shape, network.num_inputs))`)
    - **assertEqual** (`self.assertEqual(input_grad, None)`)
    - **assertEqual** (`self.assertEqual(weights_grad.shape, (batch_size, *network.output_shape, network.num_weights))`)
    - **assertEqual** (`self.assertEqual(weights_grad, None)`)
  - method `test_data_gradients`
    - **assertFalse** (`self.assertFalse(network.input_gradients)`)
    - **assertTrue** (`self.assertTrue(network.input_gradients)`)
    - **assertTrue** (`self.assertTrue(network.input_gradients)`)
- class `TestEffectiveDimension`
  - method `test_alg_results`
    - **assertAlmostEqual** (`self.assertAlmostEqual(effdim, result, 5)`)
  - method `test_qnn_type`
    - **assertAlmostEqual** (`self.assertAlmostEqual(effdim1, 1.395, 3)`)
    - **assertAlmostEqual** (`self.assertAlmostEqual(effdim1, effdim2, 5)`)
  - method `test_multiple_data`
  - method `test_inputs`
  - method `test_inputs_shapes`
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError)`)
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError)`)
  - method `test_get_fisher_information_handles_negative_model_outputs`
    - **assertEqual** (`self.assertEqual(fisher.shape, (1, qnn.num_weights, qnn.num_weights))`)
    - **assertTrue** (`self.assertTrue(np.all(np.isfinite(fisher)))`)
  - method `test_local_ed_params`
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError)`)
- class `TestEstimatorQNNV2`
  - method `test_estimator_qnn_1_1`
  - method `test_estimator_qnn_2_1`
  - method `test_estimator_qnn_1_2`
  - method `test_estimator_qnn_2_2`
  - method `test_no_input_parameters`
  - method `test_no_weight_parameters`
  - method `test_no_parameters`
  - method `test_default_observables`
  - method `test_single_observable`
  - method `test_setters_getters`
    - **assertEqual** (`self.assertEqual(estimator_qnn.circuit, isa_qc)`)
    - **assertEqual** (`self.assertEqual(estimator_qnn.observables, [op])`)
    - **assertEqual** (`self.assertEqual(estimator_qnn.input_params, [params[0]])`)
    - **assertEqual** (`self.assertEqual(estimator_qnn.weight_params, [params[1]])`)
    - **assertFalse** (`self.assertFalse(estimator_qnn.input_gradients)`)
    - **assertTrue** (`self.assertTrue(estimator_qnn.input_gradients)`)
  - method `test_qnn_qc_circuit_construction`
    - **assertEqual** (`self.assertEqual(estimator_qnn_qc.input_params, estimator_qc.input_params)`)
    - **assertEqual** (`self.assertEqual(estimator_qnn_qc.weight_params, estimator_qc.weight_params)`)
    - **assertEqual** (`self.assertEqual(estimator_qnn_qc.observables, estimator_qc.observables)`)
  - method `test_binding_order`
    - **assertAlmostEqual** (`self.assertAlmostEqual(res[0][0], 0.00040017, delta=0.1)`)
- class `TestQBayesianInference`
  - method `test_rejection_sampling`
    - **assertTrue** (`self.assertTrue(np.all([np.isclose(res[sample_key], sample_val, atol=0.08) for sample_key, sample_val in samples.items()]))`)
  - method `test_rejection_sampling_format_res`
    - **assertTrue** (`self.assertTrue(res == set(self.qbayesian.rejection_sampling(evidence=evd, format_res=True).keys()))`)
  - method `test_inference`
    - **assertTrue** (`self.assertTrue(np.all(np.isclose(true_res, res, atol=0.04)))`)
    - **assertTrue** (`self.assertTrue(samples[0] == samples[1])`)
  - method `test_parameter`
    - **assertTrue** (`self.assertTrue(self.qbayesian.threshold == 0.9)`)
    - **assertFalse** (`self.assertFalse(self.qbayesian.converged)`)
    - **assertTrue** (`self.assertTrue(self.qbayesian.limit == 0)`)
    - **assertTrue** (`self.assertTrue(self.qbayesian.converged)`)
    - **assertTrue** (`self.assertTrue(self.qbayesian.limit == 1)`)
    - **assertTrue** (`self.assertTrue(self.qbayesian.sampler == sampler)`)
    - **assertRaises** (`self.assertRaises(ValueError, msg='No ValueError in constructor with invalid input.')`)
    - **assertRaises** (`self.assertRaises(ValueError, msg='No ValueError in inference with invalid input.')`)
  - method `test_trivial_circuit`
    - **assertTrue** (`self.assertTrue(np.all(np.isclose(0.1, QBayesian(circuit=qc).inference(query={'B': 0}, evidence={'A': 1}), atol=0.04)))`)
  - method `test_trivial_circuit_V2`
    - **assertTrue** (`self.assertTrue(np.all(np.isclose(0.1, QBayesian(circuit=qc, sampler=_sampler, pass_manager=pass_manager).inference(query={'B': 0}, evidence={'A': 1}), atol=0.04)))`)
- class `TestNeuralNetworkRegressor`
  - method `test_regressor_with_estimator_qnn`
    - **assertGreater** (`self.assertGreater(score, 0.5)`)
    - **assertTrue** (`self.assertTrue(all((isinstance(value, float) for value in history['values'])))`)
    - **assertEqual** (`self.assertEqual(len(weights), qnn.num_weights)`)
    - **assertTrue** (`self.assertTrue(all((isinstance(weight, float) for weight in weights)))`)
    - **assertIsNotNone** (`self.assertIsNotNone(regressor.fit_result)`)
    - **assertIsNotNone** (`self.assertIsNotNone(regressor.weights)`)
    - **assertEqual** (`self.assertEqual(len(regressor.weights), ansatz.num_parameters)`)
  - method `test_warm_start`
    - **assertGreater** (`self.assertGreater(score, 0.5)`)
  - method `test_save_load`
    - **assertRaises** (`self.assertRaises(TypeError)`)
  - method `test_untrained`
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError, msg='regressor.predict()')`)
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError, msg='regressor.fit_result')`)
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError, msg='regressor.weights')`)
  - method `test_callback_setter`
    - **assertEqual** (`self.assertEqual(len(loss_history), 1)`)
- class `TestQSVR`
  - method `test_qsvr`
    - **assertAlmostEqual** (`self.assertAlmostEqual(mse, 0.04964456790383482, places=4)`)
  - method `test_change_kernel`
    - **assertAlmostEqual** (`self.assertAlmostEqual(mse, 0.04964456790383482, places=4)`)
  - method `test_qsvr_parameters`
    - **assertAlmostEqual** (`self.assertAlmostEqual(mse, 0.04964456790383482, places=4)`)
  - method `test_qsvr_to_string`
  - method `test_with_kernel_parameter`
    - **assertWarns** (`self.assertWarns(QiskitMachineLearningWarning)`)
  - method `test_precomputed`
  - method `test_save_load`
    - **assertRaises** (`self.assertRaises(TypeError)`)
- class `TestQSVR`
  - method `test_qsvr`
    - **assertAlmostEqual** (`self.assertAlmostEqual(mse, 0.04964456790383482, places=4)`)
  - method `test_change_kernel`
    - **assertAlmostEqual** (`self.assertAlmostEqual(mse, 0.04964456790383482, places=4)`)
  - method `test_qsvr_parameters`
    - **assertAlmostEqual** (`self.assertAlmostEqual(mse, 0.04964456790383482, places=4)`)
  - method `test_qsvc_to_string`
  - method `test_with_kernel_parameter`
    - **assertWarns** (`self.assertWarns(QiskitMachineLearningWarning)`)
  - method `test_save_load`
    - **assertRaises** (`self.assertRaises(TypeError)`)
- class `TestVQR`
  - method `test_vqr`
    - **assertGreater** (`self.assertGreater(score, 0.5)`)
  - method `test_properties`
    - **assertIsNotNone** (`self.assertIsNotNone(vqr.feature_map)`)
    - **assertIsInstance** (`self.assertIsInstance(vqr.feature_map, QuantumCircuit)`)
    - **assertEqual** (`self.assertEqual(vqr.feature_map.num_qubits, 2)`)
    - **assertIsNotNone** (`self.assertIsNotNone(vqr.ansatz)`)
    - **assertIsInstance** (`self.assertIsInstance(vqr.ansatz, QuantumCircuit)`)
    - **assertEqual** (`self.assertEqual(vqr.ansatz.num_qubits, 2)`)
    - **assertEqual** (`self.assertEqual(vqr.num_qubits, 2)`)
  - method `test_incorrect_observable`
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_vqr_v2`
    - **assertGreater** (`self.assertGreater(score, 0.5)`)
- class `TestVQC`
  - method `test_VQC`
    - **assertGreater** (`self.assertGreater(score, 0.5)`)
    - **assertTrue** (`self.assertTrue(np.all(predict == unique_labels, axis=1).any())`)
  - method `test_VQC_non_parameterized`
    - **assertGreater** (`self.assertGreater(score, 0.5)`)
  - method `test_warm_start`
    - **assertGreater** (`self.assertGreater(score, 0.5)`)
  - method `test_batches_with_incomplete_labels`
    - **assertTrue** (`self.assertTrue((np.asarray(num_classes_list) == 3).all())`)
    - **assertTrue** (`self.assertTrue((np.asarray(self.num_classes_by_batch) == 3).all())`)
  - method `test_multilabel_targets_raise_an_error`
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError)`)
  - method `test_changing_classes_raises_error`
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError)`)
  - method `test_sparse_arrays`
    - **assertGreaterEqual** (`self.assertGreaterEqual(score, 0.5)`)
  - method `test_categorical`
    - **assertGreater** (`self.assertGreater(score, 0.5)`)
    - **assertIn** (`self.assertIn(predict, ['A', 'B'])`)
  - method `test_circuit_extensions`
    - **assertEqual** (`self.assertEqual(classifier.feature_map.num_qubits, num_qubits)`)
    - **assertEqual** (`self.assertEqual(classifier.ansatz.num_qubits, num_qubits)`)
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError)`)
- class `TestNeuralNetworkClassifier`
  - method `test_classifier_with_estimator_qnn`
    - **assertGreater** (`self.assertGreater(score, 0.5)`)
    - **assertIsNotNone** (`self.assertIsNotNone(classifier.fit_result)`)
    - **assertIsNotNone** (`self.assertIsNotNone(classifier.weights)`)
    - **assertEqual** (`self.assertEqual(len(classifier.weights), ansatz.num_parameters)`)
  - method `test_classifier_with_sampler_qnn`
    - **assertGreater** (`self.assertGreater(score, 0.5)`)
    - **assertIsNotNone** (`self.assertIsNotNone(classifier.fit_result)`)
    - **assertIsNotNone** (`self.assertIsNotNone(classifier.weights)`)
    - **assertEqual** (`self.assertEqual(len(classifier.weights), num_parameters)`)
  - method `test_classifier_with_sampler_qnn_and_cross_entropy`
    - **assertGreater** (`self.assertGreater(score, 0.5)`)
  - method `test_categorical_data`
    - **assertGreater** (`self.assertGreater(score, 0.5)`)
    - **assertIn** (`self.assertIn(predict, ['A', 'B'])`)
    - **assertEqual** (`self.assertEqual(probas.shape, (6, 2))`)
    - **assertAlmostEqual** (`self.assertAlmostEqual(np.sum(proba), 1.0, places=5)`)
  - method `test_sparse_arrays`
    - **assertGreater** (`self.assertGreater(score, 0.5)`)
  - method `test_save_load`
    - **assertRaises** (`self.assertRaises(TypeError)`)
  - method `test_num_classes_data`
    - **assertEqual** (`self.assertEqual(num_classes, 2)`)
  - method `test_binary_classification_with_multiclass_data`
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError)`)
  - method `test_bad_binary_shape`
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError)`)
  - method `test_bad_one_hot_data`
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError)`)
  - method `test_untrained`
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError, msg='classifier.predict()')`)
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError, msg='classifier.predict_proba()')`)
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError, msg='classifier.fit_result')`)
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError, msg='classifier.weights')`)
  - method `test_callback_setter`
    - **assertEqual** (`self.assertEqual(len(loss_history), 1)`)
- class `TestPegasosQSVC`
  - method `test_qsvc`
    - **assertEqual** (`self.assertEqual(score, 1.0)`)
  - method `test_decision_function`
    - **assertTrue** (`self.assertTrue(np.all((decision_function > 0) == (self.label_test == 0)))`)
  - method `test_qsvc_4d`
    - **assertEqual** (`self.assertEqual(score, 1.0)`)
  - method `test_precomputed_kernel`
    - **assertEqual** (`self.assertEqual(score, 1.0)`)
  - method `test_change_kernel`
    - **assertEqual** (`self.assertEqual(score, 1)`)
  - method `test_labels`
    - **assertEqual** (`self.assertEqual(score, 1.0)`)
  - method `test_constructor`
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError)`)
    - **assertIsInstance** (`self.assertIsInstance(pegasos_qsvc.quantum_kernel, FidelityQuantumKernel)`)
    - **assertFalse** (`self.assertFalse(pegasos_qsvc.precomputed)`)
    - **assertIsNone** (`self.assertIsNone(pegasos_qsvc.quantum_kernel)`)
    - **assertTrue** (`self.assertTrue(pegasos_qsvc.precomputed)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError, PegasosQSVC, quantum_kernel=qkernel, precomputed=True)`)
  - method `test_change_kernel_types`
    - **assertEqual** (`self.assertEqual(score, 1.0)`)
  - method `test_save_load`
    - **assertRaises** (`self.assertRaises(TypeError)`)
- class `TestQSVC`
  - method `test_qsvc`
    - **assertEqual** (`self.assertEqual(score, 0.5)`)
  - method `test_change_kernel`
    - **assertEqual** (`self.assertEqual(score, 0.5)`)
  - method `test_qsvc_parameters`
    - **assertEqual** (`self.assertEqual(score, 0.5)`)
  - method `test_qsvc_to_string`
  - method `test_with_kernel_parameter`
    - **assertWarns** (`self.assertWarns(QiskitMachineLearningWarning)`)
  - method `test_save_load`
    - **assertRaises** (`self.assertRaises(TypeError)`)
- class `TestPegasosQSVC`
  - method `test_qsvc`
    - **assertEqual** (`self.assertEqual(test_score, 1.0)`)
    - **assertTrue** (`self.assertTrue(np.array_equal(predicted_labels, self.label_test))`)
    - **assertEqual** (`self.assertEqual(probas.shape, (self.label_test.shape[0], 2))`)
  - method `test_decision_function`
    - **assertTrue** (`self.assertTrue(np.all((decision_function > 0) == (self.label_test == 0)))`)
  - method `test_qsvc_4d`
    - **assertEqual** (`self.assertEqual(score, 1.0)`)
  - method `test_precomputed_kernel`
    - **assertEqual** (`self.assertEqual(score, 1.0)`)
  - method `test_change_kernel`
    - **assertEqual** (`self.assertEqual(score, 1)`)
  - method `test_labels`
    - **assertEqual** (`self.assertEqual(score, 1.0)`)
  - method `test_constructor`
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError)`)
    - **assertIsInstance** (`self.assertIsInstance(pegasos_qsvc.quantum_kernel, FidelityQuantumKernel)`)
    - **assertFalse** (`self.assertFalse(pegasos_qsvc.precomputed)`)
    - **assertIsNone** (`self.assertIsNone(pegasos_qsvc.quantum_kernel)`)
    - **assertTrue** (`self.assertTrue(pegasos_qsvc.precomputed)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError, PegasosQSVC, quantum_kernel=qkernel, precomputed=True)`)
  - method `test_change_kernel_types`
    - **assertEqual** (`self.assertEqual(score, 1.0)`)
  - method `test_save_load`
    - **assertRaises** (`self.assertRaises(TypeError)`)
- class `TestQSVC`
  - method `test_qsvc`
    - **assertEqual** (`self.assertEqual(score, 0.5)`)
  - method `test_change_kernel`
    - **assertEqual** (`self.assertEqual(score, 0.5)`)
  - method `test_qsvc_parameters`
    - **assertEqual** (`self.assertEqual(score, 0.5)`)
  - method `test_qsvc_to_string`
  - method `test_with_kernel_parameter`
    - **assertWarns** (`self.assertWarns(QiskitMachineLearningWarning)`)
  - method `test_precomputed`
  - method `test_save_load`
    - **assertRaises** (`self.assertRaises(TypeError)`)
- class `TestAdHocData`
  - method `test_ad_hoc_data`
  - method `test_ref_data`
  - method `test_entanglement_linear`
    - **assertEqual** (`self.assertEqual(training_features.shape, (20, 2))`)
    - **assertEqual** (`self.assertEqual(training_labels.shape, (20,))`)
    - **assertEqual** (`self.assertEqual(test_features.shape, (10, 2))`)
    - **assertEqual** (`self.assertEqual(test_labels.shape, (10,))`)
  - method `test_entanglement_circular`
    - **assertEqual** (`self.assertEqual(training_features.shape, (20, 2))`)
    - **assertEqual** (`self.assertEqual(training_labels.shape, (20,))`)
    - **assertEqual** (`self.assertEqual(test_features.shape, (10, 2))`)
    - **assertEqual** (`self.assertEqual(test_labels.shape, (10,))`)
  - method `test_entanglement_full`
    - **assertEqual** (`self.assertEqual(training_features.shape, (20, 2))`)
    - **assertEqual** (`self.assertEqual(training_labels.shape, (20,))`)
    - **assertEqual** (`self.assertEqual(test_features.shape, (10, 2))`)
    - **assertEqual** (`self.assertEqual(test_labels.shape, (10,))`)
  - method `test_sampling_grid`
    - **assertEqual** (`self.assertEqual(training_features.shape, (20, 2))`)
    - **assertEqual** (`self.assertEqual(training_labels.shape, (20,))`)
    - **assertEqual** (`self.assertEqual(test_features.shape, (10, 2))`)
    - **assertEqual** (`self.assertEqual(test_labels.shape, (10,))`)
  - method `test_sampling_sobol`
    - **assertEqual** (`self.assertEqual(training_features.shape, (20, 2))`)
    - **assertEqual** (`self.assertEqual(training_labels.shape, (20,))`)
    - **assertEqual** (`self.assertEqual(test_features.shape, (10, 2))`)
    - **assertEqual** (`self.assertEqual(test_labels.shape, (10,))`)
  - method `test_sampling_hypercube`
    - **assertEqual** (`self.assertEqual(training_features.shape, (20, 2))`)
    - **assertEqual** (`self.assertEqual(training_labels.shape, (20,))`)
    - **assertEqual** (`self.assertEqual(test_features.shape, (10, 2))`)
    - **assertEqual** (`self.assertEqual(test_labels.shape, (10,))`)
  - method `test_labelling_expectation`
    - **assertEqual** (`self.assertEqual(training_features.shape, (20, 2))`)
    - **assertEqual** (`self.assertEqual(training_labels.shape, (20,))`)
    - **assertEqual** (`self.assertEqual(test_features.shape, (10, 2))`)
    - **assertEqual** (`self.assertEqual(test_labels.shape, (10,))`)
  - method `test_labelling_measurement`
    - **assertEqual** (`self.assertEqual(training_features.shape, (20, 2))`)
    - **assertEqual** (`self.assertEqual(training_labels.shape, (20,))`)
    - **assertEqual** (`self.assertEqual(test_features.shape, (10, 2))`)
    - **assertEqual** (`self.assertEqual(test_labels.shape, (10,))`)
  - method `test_custom_class_labels`
    - **assertEqual** (`self.assertEqual(len(unique_labels), 2)`)
    - **assertIn** (`self.assertIn(label, unique_labels)`)
    - **assertEqual** (`self.assertEqual(training_labels_onehot.shape, (20, 2))`)
    - **assertEqual** (`self.assertEqual(test_labels_onehot.shape, (10, 2))`)
  - method `test_include_sample_total`
    - **assertEqual** (`self.assertEqual(len(result), 5)`)
  - method `test_higher_qubits`
    - **assertEqual** (`self.assertEqual(training_features.shape, (10, 4))`)
    - **assertEqual** (`self.assertEqual(test_features.shape, (6, 4))`)
  - method `test_error_cases`
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_hypercube_sampling_linear_entanglement`
    - **assertEqual** (`self.assertEqual(training_features.shape, (20, 2))`)
    - **assertEqual** (`self.assertEqual(test_features.shape, (10, 2))`)
  - method `test_custom_labels_circular_entanglement`
    - **assertEqual** (`self.assertEqual(training_features.shape, (16, 3))`)
    - **assertEqual** (`self.assertEqual(test_features.shape, (8, 3))`)
    - **assertIn** (`self.assertIn('Yes', unique_labels)`)
    - **assertIn** (`self.assertIn('No', unique_labels)`)
  - method `test_measurement_sobol_sampling`
    - **assertEqual** (`self.assertEqual(training_features.shape, (16, 3))`)
    - **assertEqual** (`self.assertEqual(test_features.shape, (8, 3))`)
  - method `test_expectation_labelling_with_gap`
    - **assertEqual** (`self.assertEqual(training_features.shape, (20, 2))`)
    - **assertEqual** (`self.assertEqual(test_features.shape, (10, 2))`)
- class `TestHamiltonianBuilders`
  - method `test_heisenberg_hermitian`
    - **assertTrue** (`self.assertTrue(_is_hermitian(ham), f'Heisenberg n={n} is not Hermitian')`)
  - method `test_haldane_hermitian`
    - **assertTrue** (`self.assertTrue(_is_hermitian(ham), f'Haldane n={n} is not Hermitian')`)
  - method `test_annni_hermitian`
    - **assertTrue** (`self.assertTrue(_is_hermitian(ham), f'ANNNI n={n} is not Hermitian')`)
  - method `test_cluster_hermitian`
    - **assertTrue** (`self.assertTrue(_is_hermitian(ham), f'Cluster n={n} is not Hermitian')`)
  - method `test_cluster_periodic_boundary`
    - **assertGreater** (`self.assertGreater(len(ham), n)`)
  - method `test_matrix_dimension`
    - **assertEqual** (`self.assertEqual(mat.shape, (dim, dim))`)
- class `TestGroundState`
  - method `test_normalization`
    - **assertAlmostEqual** (`self.assertAlmostEqual(np.linalg.norm(gs), 1.0, places=8, msg=f'{model} ground state is not normalized')`)
  - method `test_is_eigenstate`
    - **assertLess** (`self.assertLess(residual, 1e-08, msg=f'{model} eigenstate residual {residual:.2e}')`)
  - method `test_lowest_eigenvalue`
    - **assertAlmostEqual** (`self.assertAlmostEqual(e_eigsh, e_min, places=8)`)
- class `TestPhaseLabels`
  - method `test_heisenberg_phase_region`
    - **assertIn** (`self.assertIn(expected_label, set(y), msg=f"Label '{expected_label}' missing from dataset")`)
  - method `test_annni_all_phases_present`
    - **assertIn** (`self.assertIn(phase, set(y), msg=f"ANNNI phase '{phase}' missing from dataset")`)
  - method `test_cluster_all_phases_present`
    - **assertIn** (`self.assertIn(phase, set(y), msg=f"Cluster phase '{phase}' missing from dataset")`)
  - method `test_haldane_all_phases_present`
    - **assertIn** (`self.assertIn(phase, set(y), msg=f"Haldane phase '{phase}' missing from dataset")`)
- class `TestPublicAPI`
  - method `test_return_shapes_ndarray`
  - method `test_return_shapes_statevector`
    - **assertEqual** (`self.assertEqual(len(x_tr), 4)`)
    - **assertEqual** (`self.assertEqual(len(x_te), 2)`)
    - **assertIsInstance** (`self.assertIsInstance(x_tr[0], Statevector)`)
    - **assertAlmostEqual** (`self.assertAlmostEqual(np.linalg.norm(x_tr[0].data), 1.0, places=6)`)
  - method `test_one_hot_true_sums_to_one`
  - method `test_one_hot_false_returns_strings`
    - **assertTrue** (`self.assertTrue(all((isinstance(lbl, str) for lbl in y_tr)))`)
    - **assertTrue** (`self.assertTrue(set(y_tr).issubset({'trivial', 'topological'}))`)
  - method `test_include_sample_total_false`
    - **assertEqual** (`self.assertEqual(len(result), 4)`)
  - method `test_include_sample_total_true`
    - **assertEqual** (`self.assertEqual(len(result), 5)`)
    - **assertEqual** (`self.assertEqual(totals.shape, (2,))`)
    - **assertTrue** (`self.assertTrue(np.all(totals > 0))`)
  - method `test_custom_class_labels`
    - **assertTrue** (`self.assertTrue(set(y_tr).issubset({'phase_A', 'phase_B'}))`)
  - method `test_custom_class_labels_one_hot`
  - method `test_feature_normalization`
  - method `test_seed_reproducibility`
  - method `test_different_seeds_differ`
    - **assertFalse** (`self.assertFalse(np.allclose(x1, x2))`)
  - method `test_train_test_sizes_respected`
    - **assertEqual** (`self.assertEqual(len(x_tr), tr, f'train size mismatch (requested {tr})')`)
    - **assertEqual** (`self.assertEqual(len(x_te), te, f'test size mismatch (requested {te})')`)
  - method `test_balanced_classes_non_divisible`
    - **assertEqual** (`self.assertEqual(int(train_class_counts.sum()), 5)`)
    - **assertEqual** (`self.assertEqual(int(test_class_counts.sum()), 3)`)
    - **assertLessEqual** (`self.assertLessEqual(int(train_class_counts.max() - train_class_counts.min()), 1)`)
    - **assertLessEqual** (`self.assertLessEqual(int(test_class_counts.max() - test_class_counts.min()), 1)`)
  - method `test_invalid_model_raises`
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_invalid_formatting_raises`
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_n_too_small_raises`
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_wrong_class_labels_length_raises`
    - **assertRaises** (`self.assertRaises(ValueError)`)
- class `TestImportPaths`
  - method `test_importable`
    - **assertIsNotNone** (`self.assertIsNotNone(ds.phase_of_matter_data)`)
  - method `test_in_all`
    - **assertIn** (`self.assertIn('phase_of_matter_data', ds.__all__)`)
  - method `test_hamiltonian_modules_importable`
    - **assertTrue** (`self.assertTrue(hasattr(mod, 'build_hamiltonian'))`)
    - **assertTrue** (`self.assertTrue(hasattr(mod, 'sample_parameters'))`)
    - **assertTrue** (`self.assertTrue(hasattr(mod, 'PHASE_LABELS'))`)
- class `TestEntangledConcentration`
  - method `test_default_params`
  - method `test_statevector_format`
    - **assertIsInstance** (`self.assertIsInstance(state, Statevector)`)
    - **assertAlmostEqual** (`self.assertAlmostEqual(norm, 1.0, places=4)`)
  - method `test_CE_values`
    - **assertTrue** (`self.assertTrue(abs(low_ce - targets[0]) < 0.02)`)
    - **assertTrue** (`self.assertTrue(abs(high_ce - targets[1]) < 0.02)`)
  - method `test_error_raises`
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
- class `TestQNNCircuitFunction`
  - method `test_construction`
    - **assertEqual** (`self.assertEqual(circuit.num_qubits, 2)`)
    - **assertEqual** (`self.assertEqual(len(fm_params), 2)`)
    - **assertEqual** (`self.assertEqual(len(anz_params), 8)`)
  - method `test_construction_fails`
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError)`)
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError)`)
  - method `test_num_qubit_construction`
    - **assertEqual** (`self.assertEqual(circuit.num_qubits, 1)`)
    - **assertEqual** (`self.assertEqual(type(circuit), QuantumCircuit)`)
    - **assertEqual** (`self.assertEqual(len(fm_params), 1)`)
    - **assertEqual** (`self.assertEqual(len(anz_params), 4)`)
  - method `test_feature_map_construction`
    - **assertEqual** (`self.assertEqual(circuit.num_qubits, 3)`)
    - **assertEqual** (`self.assertEqual(len(fm_params), 3)`)
    - **assertEqual** (`self.assertEqual(len(anz_params), 12)`)
  - method `test_construction_for_input_mismatch`
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError)`)
- class `TestRawFeatureVectorFunction`
  - method `test_construction`
    - **assertEqual** (`self.assertEqual(circuit.num_qubits, 2)`)
    - **assertEqual** (`self.assertEqual(len(circuit.parameters), 4)`)
    - **assertRaises** (`self.assertRaises(QiskitError)`)
  - method `test_fully_bound`
    - **assertEqual** (`self.assertEqual(bound.decompose(), ref)`)
    - **assertEqual** (`self.assertEqual(circuit.num_qubits, bound.num_qubits)`)
  - method `test_partially_bound`
    - **assertEqual** (`self.assertEqual(len(circuit.parameters), 3)`)
    - **assertEqual** (`self.assertEqual(len(circuit.parameters), 2)`)
    - **assertEqual** (`self.assertEqual(bound.decompose(), ref)`)
    - **assertEqual** (`self.assertEqual(circuit.num_qubits, bound.num_qubits)`)
  - method `test_usage_in_vqc`
    - **assertGreater** (`self.assertGreater(score, 0.5)`)
  - method `test_bind_after_composition`
    - **assertTrue** (`self.assertTrue(Statevector.from_label('00').equiv(bound))`)
- class `TestCPUTorchConnector`
- class `TestCPUTorchNetworks`
- class `TestTorchNetworks`
  - method `test_hybrid_batch_gradients`
    - **assertFalse** (`self.assertFalse(param.grad is None)`)
    - **assertFalse** (`self.assertFalse(param.grad is None)`)
    - **assertAlmostEqual** (`self.assertAlmostEqual(cast(float, np.linalg.norm(sum_of_individual_gradients - batch_gradients)), 0.0, places=3)`)
    - **assertAlmostEqual** (`self.assertAlmostEqual(cast(torch.Tensor, sum_of_individual_losses).detach().cpu().numpy(), batch_loss.detach().cpu().numpy(), places=3)`)
- class `TestTorch`
- class `TestTorchConnector`
  - method `test_sampler_qnn`
  - method `test_estimator_qnn`
  - method `test_get_einsum_signature`
    - **assertRaises** (`self.assertRaises(RuntimeError)`)
- class `TestGPUTorchConnector`
- class `TestGPUTorchNetworks`
- class `TestQiskitAlgorithmGlobals`
  - method `test_random_seed_getter_qiskit`
    - **assertEqual** (`self.assertEqual(seed, 42)`)
  - method `test_random_seed_getter_local`
    - **assertEqual** (`self.assertEqual(seed, 24)`)
  - method `test_random_seed_setter_qiskit`
    - **assertEqual** (`self.assertEqual(mock_qiskit_globals.random_seed, 15)`)
    - **assertEqual** (`self.assertEqual(self.algorithm_globals._random_seed, 15)`)
  - method `test_random_seed_setter_local`
    - **assertEqual** (`self.assertEqual(self.algorithm_globals._random_seed, 7)`)
    - **assertIsNone** (`self.assertIsNone(self.algorithm_globals._random)`)
  - method `test_random_property_local`
    - **assertEqual** (`self.assertEqual(self.algorithm_globals._random_seed, 5)`)
    - **assertIsInstance** (`self.assertIsInstance(rng, np.random.Generator)`)
    - **assertEqual** (`self.assertEqual(rng.bit_generator._seed_seq.entropy, 5)`)
  - method `test_random_property_local_no_seed`
    - **assertIsNone** (`self.assertIsNone(self.algorithm_globals._random_seed)`)
    - **assertIsInstance** (`self.assertIsInstance(rng, np.random.Generator)`)
- class `TestValidateInitialPoint`
  - method `test_with_no_initial_point_or_bounds`
  - method `test_with_no_initial_point`
  - method `test_with_mismatched_params`
    - **assertRaises** (`self.assertRaises(ValueError)`)
- class `TestAdjustNumQubits`
  - method `test_all_none`
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError, derive_num_qubits_feature_map_ansatz, None, None, None)`)
  - method `test_incompatible_feature_map_ansatz`
    - **assertRaises** (`self.assertRaises(QiskitMachineLearningError, derive_num_qubits_feature_map_ansatz, None, self.properties['z1'], self.properties['ra2'])`)
  - method `test_num_qubits_is_set`
    - **assertEqual** (`self.assertEqual(num_qubits_der, num_qubits)`)
  - method `test_num_qubits_isnot_set`
    - **assertEqual** (`self.assertEqual(num_qubits_der, num_qubits)`)
- class `TestValidateBounds`
  - method `test_with_no_ansatz_bounds`
    - **assertEqual** (`self.assertEqual(bounds, [(None, None)])`)
  - method `test_with_ansatz_bounds`
    - **assertEqual** (`self.assertEqual(bounds, self.bounds)`)
  - method `test_with_mismatched_num_params`
    - **assertRaises** (`self.assertRaises(ValueError)`)
- class `TestCircuitCacheKey`
  - method `test_returns_hex_sha256`
    - **assertIsInstance** (`self.assertIsInstance(key, str)`)
    - **assertEqual** (`self.assertEqual(len(key), 64)`)
    - **assertRegex** (`self.assertRegex(key, '^[0-9a-f]{64}$')`)
  - method `test_stable_for_same_object_multiple_calls`
    - **assertEqual** (`self.assertEqual(k1, k2)`)
  - method `test_equal_for_structurally_identical_circuits`
    - **assertEqual** (`self.assertEqual(circuit_cache_key(self.qc), circuit_cache_key(qc2))`)
  - method `test_changes_when_structure_changes`
    - **assertNotEqual** (`self.assertNotEqual(k_before, k_after)`)
  - method `test_changes_when_parameters_are_bound`
    - **assertNotEqual** (`self.assertNotEqual(k_unbound, k_bound)`)
  - method `test_numeric_type_normalization`
    - **assertEqual** (`self.assertEqual(k_unbound_a, k_unbound_b)`)
    - **assertEqual** (`self.assertEqual(circuit_cache_key(qc_a_bound), circuit_cache_key(qc_b_bound))`)
  - method `test_global_phase_affects_key`
    - **assertNotEqual** (`self.assertNotEqual(circuit_cache_key(qc0), circuit_cache_key(qc1))`)
  - method `test_name_does_not_affect_key`
    - **assertEqual** (`self.assertEqual(circuit_cache_key(qc1), circuit_cache_key(qc2))`)
  - method `test_metadata_does_not_affect_key`
    - **assertEqual** (`self.assertEqual(circuit_cache_key(qc1), circuit_cache_key(qc2))`)
  - method `test_equal_after_qpy_roundtrip_load`
    - **assertEqual** (`self.assertEqual(circuit_cache_key(self.qc), circuit_cache_key(loaded))`)
  - method `test_measurement_wiring_affects_key`
    - **assertNotEqual** (`self.assertNotEqual(circuit_cache_key(qc1), circuit_cache_key(qc2))`)
  - method `test_operation_order_affects_key`
    - **assertNotEqual** (`self.assertNotEqual(circuit_cache_key(qc1), circuit_cache_key(qc2))`)
- class `TestSetDefaultBatchsize`
  - method `test_set_default_batchsize_for_spsa_with_none`
    - **assertTrue** (`self.assertTrue(updated)`)
  - method `test_set_default_batchsize_for_spsa_with_value`
    - **assertFalse** (`self.assertFalse(updated)`)
  - method `test_set_default_batchsize_for_generic_optimizer`
    - **assertFalse** (`self.assertFalse(updated)`)
- class `TestValidationFunctions`
  - method `test_validate_in_set_valid`
  - method `test_validate_in_set_invalid`
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_validate_min_valid`
  - method `test_validate_min_invalid`
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_validate_min_exclusive_valid`
  - method `test_validate_min_exclusive_invalid`
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_validate_max_valid`
  - method `test_validate_max_invalid`
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_validate_max_exclusive_valid`
  - method `test_validate_max_exclusive_invalid`
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_validate_range_valid`
  - method `test_validate_range_invalid`
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_validate_range_exclusive_valid`
  - method `test_validate_range_exclusive_invalid`
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_validate_range_exclusive_min_valid`
  - method `test_validate_range_exclusive_min_invalid`
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
  - method `test_validate_range_exclusive_max_valid`
  - method `test_validate_range_exclusive_max_invalid`
    - **assertRaises** (`self.assertRaises(ValueError)`)
    - **assertRaises** (`self.assertRaises(ValueError)`)
- class `TestLossFunctions`
  - method `test_cross_entropy_loss`
  - method `test_l1_l2_loss`
- class `TestRegressionKernelLoss`
  - method `test_regression_loss_fit`
    - **assertTrue** (`self.assertTrue(np.all(qkt_result.quantum_kernel.parameter_values))`)
    - **assertTrue** (`self.assertTrue(np.isfinite(score))`)
  - method `test_loss_strings`
    - **assertIsInstance** (`self.assertIsInstance(qkt.loss, loss_cls)`)

# Assertion functions

## assertAlmostEqual

Fail if the two objects are unequal as determined by their
difference rounded to the given number of decimal places
(default 7) and comparing to zero, or by comparing that the
difference between the two objects is more than the given
delta.

Note that decimal places (from zero) are usually not the same
as significant digits (measured from the most significant digit).

If the two objects compare equal then they will automatically
compare almost equal.

## assertDictEqual

_no doc comment found_

## assertEqual

Fail if the two objects are unequal as determined by the `==`
operator.

## assertFalse

Check that the expression is false.

## assertGreater

Just like `self.assertTrue(a > b)`, but with a nicer default message.

## assertGreaterEqual

Just like `self.assertTrue(a >= b)`, but with a nicer default message.

## assertIn

Just like `self.assertTrue(a in b)`, but with a nicer default message.

## assertIsInstance

Same as `self.assertTrue(isinstance(obj, cls))`, with a nicer default message.

## assertIsNone

Same as `self.assertTrue(obj is None)`, with a nicer default message.

## assertIsNotNone

Included for symmetry with `assertIsNone`.

## assertLess

Just like `self.assertTrue(a < b)`, but with a nicer default message.

## assertLessEqual

Just like `self.assertTrue(a <= b)`, but with a nicer default message.

## assertListEqual

A list-specific equality assertion.

Args:
- `list1`: The first list to compare.
- `list2`: The second list to compare.
- `msg`: Optional message to use on failure instead of a list of differences.

## assertNotEqual

Fail if the two objects are equal as determined by the `!=`
operator.
        
## assertRaises

Fail unless an exception of class expected_exception is raised
by the callable when invoked with specified positional and
keyword arguments. If a different type of exception is
raised, it will not be caught, and the test case will be
deemed to have suffered an error, exactly as for an
unexpected exception.

If called with the callable and arguments omitted, will return a
context object used like this:

```py
with self.assertRaises(SomeException):
  do_something()
```

An optional keyword argument 'msg' can be provided when assertRaises
is used as a context object.

The context manager keeps a reference to the exception as
the 'exception' attribute. This allows you to inspect the
exception after the assertion:

```py
with self.assertRaises(SomeException) as cm:
  do_something()
the_exception = cm.exception
self.assertEqual(the_exception.error_code, 3)
```

## assertRegex

Fail the test unless the text matches the regular expression.

## assertTrue

Check that the expression is true.

## assertWarns

Fail unless a warning of class warnClass is triggered
by the callable when invoked with specified positional and
keyword arguments.  If a different type of warning is
triggered, it will not be handled: depending on the other
warning filtering rules in effect, it might be silenced, printed
out, or raised as an exception.

If called with the callable and arguments omitted, will return a
context object used like this:

```py
with self.assertWarns(SomeWarning):
  do_something()
```

An optional keyword argument 'msg' can be provided when assertWarns
is used as a context object.

The context manager keeps a reference to the first matching
warning as the 'warning' attribute; similarly, the 'filename'
and 'lineno' attributes give you information about the line
of Python code from which the warning was triggered.
This allows you to inspect the warning after the assertion:

```py
with self.assertWarns(SomeWarning) as cm:
  do_something()
the_warning = cm.warning
self.assertEqual(the_warning.some_attribute, 147)
```
